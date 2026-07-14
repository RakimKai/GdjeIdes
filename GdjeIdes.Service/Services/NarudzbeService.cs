using GdjeIdes.Model.DTOs;
using GdjeIdes.Model.Exceptions;
using GdjeIdes.Model.Helpers;
using GdjeIdes.Model.Models;
using GdjeIdes.Model.Requests;
using GdjeIdes.Model.SearchObjects;
using GdjeIdes.Service.Database;
using GdjeIdes.Service.Interfaces;
using GdjeIdes.Service.StateMachine;
using MapsterMapper;
using Microsoft.EntityFrameworkCore;

namespace GdjeIdes.Service.Services;

public class NarudzbeService : BaseService<NarudzbaDTO, NarudzbeSearchObject, Narudzbe>, INarudzbeService
{
    private readonly IServiceProvider _serviceProvider;
    private const decimal NaknadaPostotak = 0.05m;

    public NarudzbeService(GdjeIdesContext context, IMapper mapper, IServiceProvider serviceProvider)
        : base(context, mapper)
    {
        _serviceProvider = serviceProvider;
    }

    protected override IQueryable<Narudzbe> AddFilter(IQueryable<Narudzbe> query, NarudzbeSearchObject search)
    {
        if (search.KorisnikId.HasValue)
            query = query.Where(n => n.KorisnikId == search.KorisnikId.Value);

        if (!string.IsNullOrWhiteSpace(search.BrojNarudzbe))
            query = query.Where(n => n.BrojNarudzbe.Contains(search.BrojNarudzbe));

        if (!string.IsNullOrWhiteSpace(search.Status))
            query = query.Where(n => n.Status == search.Status);

        if (search.DatumOd.HasValue)
            query = query.Where(n => n.DatumNarudzbe >= search.DatumOd.Value);

        if (search.DatumDo.HasValue)
            query = query.Where(n => n.DatumNarudzbe <= search.DatumDo.Value);

        return query.OrderByDescending(n => n.DatumNarudzbe);
    }

    protected override IQueryable<Narudzbe> AddInclude(IQueryable<Narudzbe> query, NarudzbeSearchObject search)
    {
        if (search.IncludeStavke)
        {
            query = query
                .Include(n => n.Korisnik)
                .Include(n => n.Stavke)
                    .ThenInclude(s => s.TipKarte)
                        .ThenInclude(t => t.Dogadjaj)
                .Include(n => n.Stavke)
                    .ThenInclude(s => s.Karte);
        }
        return query;
    }

    public override async Task<NarudzbaDTO> GetByIdAsync(int id)
    {
        var narudzba = await Context.Narudzbe
            .Include(n => n.Korisnik)
            .Include(n => n.Stavke).ThenInclude(s => s.TipKarte).ThenInclude(t => t.Dogadjaj)
            .Include(n => n.Stavke).ThenInclude(s => s.Karte)
            .FirstOrDefaultAsync(n => n.Id == id);

        if (narudzba == null) throw new UserException("Narudžba nije pronađena");
        return Mapper.Map<NarudzbaDTO>(narudzba);
    }

    public async Task<PagedResult<NarudzbaDTO>> GetByKorisnikAsync(int korisnikId, NarudzbeSearchObject search)
    {
        search.KorisnikId = korisnikId;
        search.IncludeStavke = true;
        return await GetAsync(search);
    }

    public async Task<NarudzbaDTO> KreirajAsync(int korisnikId, NarudzbaInsertRequest request)
    {
        if (request.Stavke == null || request.Stavke.Count == 0)
            throw new UserException("Narudžba mora imati barem jednu stavku");

        var tipKarteIds = request.Stavke.Select(s => s.TipKarteId).Distinct().ToList();
        var tipovi = await Context.TipoviKarata
            .Where(t => tipKarteIds.Contains(t.Id))
            .Include(t => t.Dogadjaj)
            .ToListAsync();

        if (tipovi.Count != tipKarteIds.Count)
            throw new UserException("Jedan ili više tipova karata ne postoji");

        foreach (var stavka in request.Stavke)
        {
            var tip = tipovi.First(t => t.Id == stavka.TipKarteId);
            var dostupno = tip.UkupnoKarata - tip.ProdanoKarata;
            if (stavka.Kolicina > dostupno)
                throw new UserException($"Nedovoljno dostupnih karata za '{tip.Naziv}'. Dostupno: {dostupno}, traženo: {stavka.Kolicina}.");
            if (tip.Dogadjaj.Datum.Date < DateTime.UtcNow.Date)
                throw new UserException($"Događaj '{tip.Dogadjaj.Naziv}' je već prošao");
        }

        var medjuzbir = request.Stavke.Sum(s =>
        {
            var tip = tipovi.First(t => t.Id == s.TipKarteId);
            return tip.Cijena * s.Kolicina;
        });

        // Promo kod (hard-coded skup za demo)
        var popustPostotak = 0m;
        var normalizedPromo = request.PromoKod?.Trim().ToUpperInvariant();
        if (!string.IsNullOrEmpty(normalizedPromo))
        {
            popustPostotak = normalizedPromo switch
            {
                "WELCOME10" => 0.10m,
                "STUDENT15" => 0.15m,
                "RS220" => 0.20m,
                _ => throw new UserException($"Promo kod '{request.PromoKod}' nije važeći.")
            };
        }
        var popust = Math.Round(medjuzbir * popustPostotak, 2);
        var medjuzbirSPopustom = medjuzbir - popust;
        var naknada = Math.Round(medjuzbirSPopustom * NaknadaPostotak, 2);
        var ukupno = medjuzbirSPopustom + naknada;

        var narudzba = new Narudzbe
        {
            KorisnikId = korisnikId,
            BrojNarudzbe = GenerirajBrojNarudzbe(),
            DatumNarudzbe = DateTime.UtcNow,
            Medjuzbir = medjuzbirSPopustom,
            NaknadaZaUslugu = naknada,
            UkupanIznos = ukupno,
            Status = "Pending",
            PromoKod = string.IsNullOrEmpty(normalizedPromo) ? null : normalizedPromo,
            Stavke = request.Stavke.Select(s =>
            {
                var tip = tipovi.First(t => t.Id == s.TipKarteId);
                return new NarudzbeStavke
                {
                    TipKarteId = s.TipKarteId,
                    Kolicina = s.Kolicina,
                    CijenaPoKomadu = tip.Cijena,
                    Ukupno = tip.Cijena * s.Kolicina
                };
            }).ToList()
        };

        Context.Narudzbe.Add(narudzba);
        await Context.SaveChangesAsync();

        return await GetByIdAsync(narudzba.Id);
    }

    public async Task<NarudzbaDTO> OznaciPlacenoAsync(int narudzbaId, string? stripeSessionId = null, string? stripePaymentIntentId = null)
    {
        var narudzba = await Context.Narudzbe.FirstOrDefaultAsync(n => n.Id == narudzbaId)
            ?? throw new UserException("Narudžba nije pronađena");

        var state = BaseNarudzbaState.Create(_serviceProvider, narudzba.Status);
        await state.PotvrdiPlacanjeAsync(narudzba, stripeSessionId, stripePaymentIntentId);

        return await GetByIdAsync(narudzbaId);
    }

    public async Task<NarudzbaDTO> RefundirajAsync(int narudzbaId)
    {
        var narudzba = await Context.Narudzbe.FirstOrDefaultAsync(n => n.Id == narudzbaId)
            ?? throw new UserException("Narudžba nije pronađena");

        var state = BaseNarudzbaState.Create(_serviceProvider, narudzba.Status);
        await state.RefundirajAsync(narudzba);

        return await GetByIdAsync(narudzbaId);
    }

    public async Task<NarudzbaDTO> OtkaziAsync(int narudzbaId)
    {
        var narudzba = await Context.Narudzbe.FirstOrDefaultAsync(n => n.Id == narudzbaId)
            ?? throw new UserException("Narudžba nije pronađena");

        var state = BaseNarudzbaState.Create(_serviceProvider, narudzba.Status);
        await state.OtkaziAsync(narudzba);

        return await GetByIdAsync(narudzbaId);
    }

    private static string GenerirajBrojNarudzbe()
    {
        var random = Guid.NewGuid().ToString("N").Substring(0, 6).ToUpper();
        return $"GIE-{DateTime.UtcNow.Year}-{random}";
    }
}
