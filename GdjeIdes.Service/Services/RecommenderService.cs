using GdjeIdes.Model.DTOs;
using GdjeIdes.Model.Models;
using GdjeIdes.Service.Database;
using GdjeIdes.Service.Interfaces;
using GdjeIdes.Service.Recommender;
using MapsterMapper;
using Microsoft.EntityFrameworkCore;
using Microsoft.ML;
using Microsoft.ML.Trainers;

namespace GdjeIdes.Service.Services;

public class RecommenderService : IRecommenderService
{
    private readonly GdjeIdesContext _context;
    private readonly IMapper _mapper;

    private static readonly object _lock = new();
    private static MLContext? _mlContext;
    private static ITransformer? _model;
    private static DateTime _lastTrained = DateTime.MinValue;
    private static readonly TimeSpan _cacheTtl = TimeSpan.FromHours(6);

    public RecommenderService(GdjeIdesContext context, IMapper mapper)
    {
        _context = context;
        _mapper = mapper;
    }

    public async Task<IList<DogadjajDTO>> GetZaVasAsync(int korisnikId, int count = 10)
    {
        await EnsureTrainedAsync();

        var aktivni = await BaseDogadjajiQuery()
            .Where(d => !_context.Narudzbe
                .Where(n => n.KorisnikId == korisnikId && n.Status == "Paid")
                .SelectMany(n => n.Stavke)
                .Select(s => s.TipKarte.DogadjajId)
                .Contains(d.Id))
            .ToListAsync();

        if (aktivni.Count == 0)
            return new List<DogadjajDTO>();

        IEnumerable<Dogadjaji> ordered;

        if (_model != null && _mlContext != null)
        {
            var engine = _mlContext.Model.CreatePredictionEngine<EventEntry, EventPrediction>(_model);
            ordered = aktivni
                .Select(d => new
                {
                    Dogadjaj = d,
                    Score = engine.Predict(new EventEntry
                    {
                        KorisnikId = (uint)korisnikId,
                        DogadjajId = (uint)d.Id
                    }).Score
                })
                .OrderByDescending(x => x.Score)
                .Select(x => x.Dogadjaj);
        }
        else
        {
            ordered = await FallbackZaVasAsync(korisnikId, aktivni);
        }

        var top = ordered.Take(count).ToList();
        return _mapper.Map<List<DogadjajDTO>>(top);
    }

    public async Task<IList<DogadjajDTO>> GetSlicneAsync(int dogadjajId, int count = 10)
    {
        var izvor = await _context.Dogadjaji
            .Include(d => d.DogadjajiKategorije)
            .Include(d => d.DogadjajiIzvodjaci)
            .FirstOrDefaultAsync(d => d.Id == dogadjajId);

        if (izvor == null)
            return new List<DogadjajDTO>();

        var kategorijeIds = izvor.DogadjajiKategorije.Select(dk => dk.KategorijaId).ToList();
        var izvodjaciIds = izvor.DogadjajiIzvodjaci.Select(di => di.IzvodjacId).ToList();

        var kandidati = await BaseDogadjajiQuery()
            .Where(d => d.Id != dogadjajId)
            .ToListAsync();

        var rangirani = kandidati
            .Select(d => new
            {
                Dogadjaj = d,
                Score =
                    d.DogadjajiKategorije.Count(dk => kategorijeIds.Contains(dk.KategorijaId)) * 2
                    + d.DogadjajiIzvodjaci.Count(di => izvodjaciIds.Contains(di.IzvodjacId)) * 3
                    + (d.OrganizatorId == izvor.OrganizatorId ? 1 : 0)
                    + (d.MjestoId == izvor.MjestoId ? 1 : 0)
            })
            .Where(x => x.Score > 0)
            .OrderByDescending(x => x.Score)
            .ThenByDescending(x => x.Dogadjaj.ProsjecnaOcjena)
            .Take(count)
            .Select(x => x.Dogadjaj)
            .ToList();

        return _mapper.Map<List<DogadjajDTO>>(rangirani);
    }

    public async Task<IList<DogadjajDTO>> GetTrendingAsync(int count = 10)
    {
        var lista = await BaseDogadjajiQuery()
            .OrderByDescending(d => d.BrojProdanihKarata)
            .ThenByDescending(d => d.BrojPregleda)
            .ThenByDescending(d => d.ProsjecnaOcjena)
            .Take(count)
            .ToListAsync();

        return _mapper.Map<List<DogadjajDTO>>(lista);
    }

    public async Task<IList<DogadjajDTO>> GetNearbyAsync(double latitude, double longitude, double radiusKm = 50, int count = 20)
    {
        var sviAktivni = await BaseDogadjajiQuery()
            .Where(d => d.Mjesto.Latitude != null && d.Mjesto.Longitude != null)
            .ToListAsync();

        var sRastojanjem = sviAktivni
            .Select(d => new
            {
                Dogadjaj = d,
                Udaljenost = Haversine(latitude, longitude, d.Mjesto.Latitude!.Value, d.Mjesto.Longitude!.Value)
            })
            .Where(x => x.Udaljenost <= radiusKm)
            .OrderBy(x => x.Udaljenost)
            .Take(count)
            .Select(x => x.Dogadjaj)
            .ToList();

        return _mapper.Map<List<DogadjajDTO>>(sRastojanjem);
    }

    public async Task<string> TrainAsync()
    {
        await TrainInternalAsync(force: true);
        return $"Model treniran u {_lastTrained:yyyy-MM-dd HH:mm:ss} UTC";
    }

    private async Task EnsureTrainedAsync()
    {
        if (_model == null || DateTime.UtcNow - _lastTrained > _cacheTtl)
            await TrainInternalAsync(force: false);
    }

    private async Task TrainInternalAsync(bool force)
    {
        // Skupljanje signala: kupljene karte (težina 5), recenzije (težina = ocjena)
        var kupovine = await _context.NarudzbeStavke
            .Include(s => s.Narudzba)
            .Include(s => s.TipKarte)
            .Where(s => s.Narudzba.Status == "Paid")
            .Select(s => new { s.Narudzba.KorisnikId, DogadjajId = s.TipKarte.DogadjajId })
            .ToListAsync();

        var recenzije = await _context.Recenzije
            .Where(r => !r.IsHidden)
            .Select(r => new { r.KorisnikId, r.DogadjajId, r.Ocjena })
            .ToListAsync();

        var entries = new List<EventEntry>();
        entries.AddRange(kupovine.Select(k => new EventEntry
        {
            KorisnikId = (uint)k.KorisnikId,
            DogadjajId = (uint)k.DogadjajId,
            Label = 5f
        }));
        entries.AddRange(recenzije.Select(r => new EventEntry
        {
            KorisnikId = (uint)r.KorisnikId,
            DogadjajId = (uint)r.DogadjajId,
            Label = r.Ocjena
        }));

        if (entries.Count < 5)
        {
            // Premalo podataka za treniranje; fallback ostaje
            lock (_lock)
            {
                _model = null;
                _lastTrained = DateTime.UtcNow;
            }
            return;
        }

        var mlContext = new MLContext(seed: 0);
        var dataView = mlContext.Data.LoadFromEnumerable(entries);

        var options = new MatrixFactorizationTrainer.Options
        {
            MatrixColumnIndexColumnName = nameof(EventEntry.KorisnikId),
            MatrixRowIndexColumnName = nameof(EventEntry.DogadjajId),
            LabelColumnName = nameof(EventEntry.Label),
            NumberOfIterations = 20,
            ApproximationRank = 64,
            Quiet = true
        };

        var pipeline = mlContext.Recommendation().Trainers.MatrixFactorization(options);
        var model = pipeline.Fit(dataView);

        lock (_lock)
        {
            _mlContext = mlContext;
            _model = model;
            _lastTrained = DateTime.UtcNow;
        }
    }

    private async Task<IEnumerable<Dogadjaji>> FallbackZaVasAsync(int korisnikId, List<Dogadjaji> kandidati)
    {
        // Content-based: kategorije/izvođači/organizatori iz korisnikove istorije + pratitelja
        var korisnikDogadjaji = await _context.NarudzbeStavke
            .Where(s => s.Narudzba.KorisnikId == korisnikId && s.Narudzba.Status == "Paid")
            .Select(s => s.TipKarte.DogadjajId)
            .Distinct()
            .ToListAsync();

        var omiljeneKategorije = await _context.DogadjajiKategorije
            .Where(dk => korisnikDogadjaji.Contains(dk.DogadjajId))
            .GroupBy(dk => dk.KategorijaId)
            .Select(g => new { Id = g.Key, Count = g.Count() })
            .ToDictionaryAsync(x => x.Id, x => x.Count);

        var praceniIzvodjaciIds = await _context.PratiteljiIzvodjaca
            .Where(p => p.KorisnikId == korisnikId).Select(p => p.IzvodjacId).ToListAsync();
        var praceniOrganizatoriIds = await _context.PratiteljiOrganizatora
            .Where(p => p.KorisnikId == korisnikId).Select(p => p.OrganizatorId).ToListAsync();

        return kandidati
            .Select(d => new
            {
                Dogadjaj = d,
                Score =
                    d.DogadjajiKategorije.Sum(dk => omiljeneKategorije.GetValueOrDefault(dk.KategorijaId, 0)) * 1.0
                    + d.DogadjajiIzvodjaci.Count(di => praceniIzvodjaciIds.Contains(di.IzvodjacId)) * 3.0
                    + (praceniOrganizatoriIds.Contains(d.OrganizatorId) ? 2.0 : 0.0)
                    + (double)d.ProsjecnaOcjena * 0.5
            })
            .OrderByDescending(x => x.Score)
            .ThenByDescending(x => x.Dogadjaj.Datum)
            .Select(x => x.Dogadjaj);
    }

    private IQueryable<Dogadjaji> BaseDogadjajiQuery()
    {
        return _context.Dogadjaji
            .Include(d => d.Mjesto)
            .Include(d => d.Organizator)
            .Include(d => d.DogadjajiKategorije)
            .Include(d => d.DogadjajiIzvodjaci)
            .Where(d => d.Status == "Aktivan" && d.Datum >= DateTime.UtcNow.Date);
    }

    private static double Haversine(double lat1, double lon1, double lat2, double lon2)
    {
        const double R = 6371.0;
        var dLat = ToRad(lat2 - lat1);
        var dLon = ToRad(lon2 - lon1);
        var a = Math.Sin(dLat / 2) * Math.Sin(dLat / 2)
                + Math.Cos(ToRad(lat1)) * Math.Cos(ToRad(lat2))
                * Math.Sin(dLon / 2) * Math.Sin(dLon / 2);
        var c = 2 * Math.Atan2(Math.Sqrt(a), Math.Sqrt(1 - a));
        return R * c;
    }

    private static double ToRad(double deg) => deg * Math.PI / 180.0;
}
