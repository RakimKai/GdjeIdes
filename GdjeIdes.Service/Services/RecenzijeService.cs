using System.Security.Claims;
using GdjeIdes.Model.DTOs;
using GdjeIdes.Model.Exceptions;
using GdjeIdes.Model.Helpers;
using GdjeIdes.Model.Models;
using GdjeIdes.Model.Requests;
using GdjeIdes.Model.SearchObjects;
using GdjeIdes.Service.Database;
using GdjeIdes.Service.Interfaces;
using MapsterMapper;
using Microsoft.AspNetCore.Http;
using Microsoft.EntityFrameworkCore;

namespace GdjeIdes.Service.Services;

public class RecenzijeService : BaseCRUDService<RecenzijaDTO, RecenzijeSearchObject, Recenzije, RecenzijeInsertRequest, RecenzijeUpdateRequest>, IRecenzijeService
{
    private readonly IObavijestiService _obavijestiService;
    private readonly IHttpContextAccessor? _httpContext;

    public RecenzijeService(GdjeIdesContext context, IMapper mapper, IObavijestiService obavijestiService, IHttpContextAccessor? httpContext = null)
        : base(context, mapper)
    {
        _obavijestiService = obavijestiService;
        _httpContext = httpContext;
    }

    private int? CurrentUserIdOrNull()
    {
        var user = _httpContext?.HttpContext?.User;
        if (user?.Identity?.IsAuthenticated != true) return null;
        var sub = user.FindFirst(ClaimTypes.NameIdentifier)?.Value ?? user.FindFirst("sub")?.Value;
        return int.TryParse(sub, out var id) ? id : null;
    }

    private async Task PopulateJeLajkovanaAsync(IEnumerable<RecenzijaDTO> dtos)
    {
        var uid = CurrentUserIdOrNull();
        if (uid == null) return;
        var ids = dtos.Select(d => d.Id).ToList();
        if (ids.Count == 0) return;
        var lajkIds = await Context.RecenzijeLajkovi
            .Where(l => l.KorisnikId == uid.Value && ids.Contains(l.RecenzijaId))
            .Select(l => l.RecenzijaId)
            .ToListAsync();
        var set = lajkIds.ToHashSet();
        foreach (var d in dtos)
            d.JeLajkovana = set.Contains(d.Id);
    }

    public override async Task<PagedResult<RecenzijaDTO>> GetAsync(RecenzijeSearchObject search)
    {
        var result = await base.GetAsync(search);
        await PopulateJeLajkovanaAsync(result.Results);
        return result;
    }

    public override async Task<RecenzijaDTO> GetByIdAsync(int id)
    {
        var dto = await base.GetByIdAsync(id);
        if (dto != null) await PopulateJeLajkovanaAsync(new[] { dto });
        return dto!;
    }

    protected override IQueryable<Recenzije> AddFilter(IQueryable<Recenzije> query, RecenzijeSearchObject search)
    {
        if (search.IsHidden.HasValue)
            query = query.Where(r => r.IsHidden == search.IsHidden.Value);
        else
            query = query.Where(r => !r.IsHidden);

        if (search.KorisnikId.HasValue)
            query = query.Where(r => r.KorisnikId == search.KorisnikId.Value);

        if (search.DogadjajId.HasValue)
            query = query.Where(r => r.DogadjajId == search.DogadjajId.Value);

        if (search.OcjenaOd.HasValue)
            query = query.Where(r => r.Ocjena >= search.OcjenaOd.Value);

        if (search.OcjenaDo.HasValue)
            query = query.Where(r => r.Ocjena <= search.OcjenaDo.Value);

        if (search.Preporucuje.HasValue)
            query = query.Where(r => r.Preporucuje == search.Preporucuje.Value);

        query = search.OrderBy switch
        {
            "Ocjena" => search.OrderDescending ? query.OrderByDescending(r => r.Ocjena) : query.OrderBy(r => r.Ocjena),
            "BrojLajkova" => search.OrderDescending ? query.OrderByDescending(r => r.BrojLajkova) : query.OrderBy(r => r.BrojLajkova),
            _ => search.OrderDescending ? query.OrderByDescending(r => r.DatumKreiranja) : query.OrderByDescending(r => r.DatumKreiranja)
        };

        return query;
    }

    protected override IQueryable<Recenzije> AddInclude(IQueryable<Recenzije> query, RecenzijeSearchObject search)
    {
        if (search.IncludeKorisnik)
            query = query.Include(r => r.Korisnik);
        if (search.IncludeDogadjaj)
            query = query.Include(r => r.Dogadjaj);
        return query;
    }

    public async Task<RecenzijaDTO> KreirajZaKorisnikaAsync(int korisnikId, RecenzijeInsertRequest request)
    {
        if (!await Context.Dogadjaji.AnyAsync(d => d.Id == request.DogadjajId))
            throw new UserException("Događaj ne postoji");

        if (await Context.Recenzije.AnyAsync(r => r.KorisnikId == korisnikId && r.DogadjajId == request.DogadjajId))
            throw new UserException("Već ste ostavili recenziju za ovaj događaj");

        // Provjera da je korisnik kupio kartu za događaj
        var imaKartu = await Context.Karte
            .AnyAsync(k => k.NarudzbaStavka.Narudzba.KorisnikId == korisnikId
                          && k.NarudzbaStavka.TipKarte.DogadjajId == request.DogadjajId
                          && k.NarudzbaStavka.Narudzba.Status == "Paid");
        if (!imaKartu)
            throw new UserException("Možete ocjenjivati samo događaje za koje imate kupljenu kartu");

        var recenzija = new Recenzije
        {
            KorisnikId = korisnikId,
            DogadjajId = request.DogadjajId,
            Ocjena = request.Ocjena,
            Tekst = request.Tekst,
            FotografijeUrls = request.FotografijeUrls,
            Preporucuje = request.Preporucuje,
            DatumKreiranja = DateTime.UtcNow
        };

        Context.Recenzije.Add(recenzija);
        await Context.SaveChangesAsync();

        await RecalcDogadjajOcjena(request.DogadjajId);

        return Mapper.Map<RecenzijaDTO>(recenzija);
    }

    public override async Task<RecenzijaDTO> UpdateAsync(int id, RecenzijeUpdateRequest request)
    {
        var recenzija = await Context.Recenzije.FindAsync(id)
            ?? throw new UserException("Recenzija nije pronađena");

        if (request.Ocjena.HasValue) recenzija.Ocjena = request.Ocjena.Value;
        if (request.Tekst != null) recenzija.Tekst = request.Tekst;
        if (request.FotografijeUrls != null) recenzija.FotografijeUrls = request.FotografijeUrls;
        if (request.Preporucuje.HasValue) recenzija.Preporucuje = request.Preporucuje.Value;

        await Context.SaveChangesAsync();
        await RecalcDogadjajOcjena(recenzija.DogadjajId);
        return Mapper.Map<RecenzijaDTO>(recenzija);
    }

    public override async Task<RecenzijaDTO> DeleteAsync(int id)
    {
        var recenzija = await Context.Recenzije.FindAsync(id)
            ?? throw new UserException("Recenzija nije pronađena");
        var dogadjajId = recenzija.DogadjajId;
        Context.Recenzije.Remove(recenzija);
        await Context.SaveChangesAsync();
        await RecalcDogadjajOcjena(dogadjajId);
        return Mapper.Map<RecenzijaDTO>(recenzija);
    }

    public async Task<RecenzijaDTO> LajkajAsync(int recenzijaId, int korisnikId)
    {
        var recenzija = await Context.Recenzije
            .Include(r => r.Korisnik)
            .FirstOrDefaultAsync(r => r.Id == recenzijaId)
            ?? throw new UserException("Recenzija nije pronađena");

        recenzija.BrojLajkova += 1;
        await Context.SaveChangesAsync();

        if (recenzija.KorisnikId != korisnikId)
        {
            await _obavijestiService.KreirajAsync(new ObavijestInsertRequest
            {
                PrimateljId = recenzija.KorisnikId,
                Tip = "LajkRecenzije",
                Naslov = "Neko je lajkao vašu recenziju",
                Poruka = $"Vaša recenzija ima {recenzija.BrojLajkova} lajkova",
                RelatedEntityId = recenzija.Id
            });
        }

        return Mapper.Map<RecenzijaDTO>(recenzija);
    }

    public async Task<PagedResult<RecenzijaDTO>> GetTrendingAsync(RecenzijeSearchObject search)
    {
        search.OrderBy = "BrojLajkova";
        search.OrderDescending = true;
        search.IncludeKorisnik = true;
        search.IncludeDogadjaj = true;
        return await GetAsync(search);
    }

    public async Task<PagedResult<RecenzijaDTO>> GetOdPracenihAsync(int korisnikId, RecenzijeSearchObject search)
    {
        var praceniIds = await Context.Pratitelji
            .Where(p => p.PratiteljId == korisnikId)
            .Select(p => p.KorisnikId)
            .ToListAsync();

        var query = Context.Recenzije
            .Where(r => !r.IsHidden && praceniIds.Contains(r.KorisnikId))
            .Include(r => r.Korisnik)
            .Include(r => r.Dogadjaj)
            .OrderByDescending(r => r.DatumKreiranja);

        return await Paginate(query, search);
    }

    public async Task<PagedResult<RecenzijaDTO>> GetZaVasAsync(int korisnikId, RecenzijeSearchObject search)
    {
        // Personalizacija: recenzije za događaje iz kategorija/izvođača/organizatora koje korisnik prati
        var praceniIzvodjaciIds = await Context.PratiteljiIzvodjaca
            .Where(p => p.KorisnikId == korisnikId).Select(p => p.IzvodjacId).ToListAsync();
        var praceniOrganizatoriIds = await Context.PratiteljiOrganizatora
            .Where(p => p.KorisnikId == korisnikId).Select(p => p.OrganizatorId).ToListAsync();

        var dogadjajiIds = await Context.Dogadjaji
            .Where(d => praceniOrganizatoriIds.Contains(d.OrganizatorId)
                       || d.DogadjajiIzvodjaci.Any(di => praceniIzvodjaciIds.Contains(di.IzvodjacId)))
            .Select(d => d.Id)
            .ToListAsync();

        var query = Context.Recenzije
            .Where(r => !r.IsHidden && dogadjajiIds.Contains(r.DogadjajId))
            .Include(r => r.Korisnik)
            .Include(r => r.Dogadjaj)
            .OrderByDescending(r => r.BrojLajkova)
            .ThenByDescending(r => r.DatumKreiranja);

        return await Paginate(query, search);
    }

    private async Task<PagedResult<RecenzijaDTO>> Paginate(IQueryable<Recenzije> query, RecenzijeSearchObject search)
    {
        var count = await query.CountAsync();
        if (search.Page.HasValue && search.PageSize.HasValue)
            query = query.Skip((search.Page.Value - 1) * search.PageSize.Value).Take(search.PageSize.Value);
        var list = await query.ToListAsync();
        return new PagedResult<RecenzijaDTO>
        {
            Count = count,
            Results = Mapper.Map<List<RecenzijaDTO>>(list)
        };
    }

    public async Task<(bool jeLajkovana, int brojLajkova)> ToggleLajkAsync(int recenzijaId, int korisnikId)
    {
        var recenzija = await Context.Recenzije.FirstOrDefaultAsync(r => r.Id == recenzijaId)
            ?? throw new UserException("Recenzija nije pronađena");

        var postojeci = await Context.RecenzijeLajkovi
            .FirstOrDefaultAsync(l => l.RecenzijaId == recenzijaId && l.KorisnikId == korisnikId);

        bool jeLajkovana;
        if (postojeci != null)
        {
            Context.RecenzijeLajkovi.Remove(postojeci);
            jeLajkovana = false;
        }
        else
        {
            Context.RecenzijeLajkovi.Add(new RecenzijaLajk
            {
                RecenzijaId = recenzijaId,
                KorisnikId = korisnikId,
                DatumLajkovanja = DateTime.UtcNow
            });
            jeLajkovana = true;
        }
        await Context.SaveChangesAsync();

        var brojLajkova = await Context.RecenzijeLajkovi.CountAsync(l => l.RecenzijaId == recenzijaId);
        recenzija.BrojLajkova = brojLajkova;
        await Context.SaveChangesAsync();

        if (jeLajkovana && recenzija.KorisnikId != korisnikId)
        {
            await _obavijestiService.KreirajAsync(new ObavijestInsertRequest
            {
                PrimateljId = recenzija.KorisnikId,
                Tip = "LajkRecenzije",
                Naslov = "Neko je lajkao vašu recenziju",
                Poruka = $"Vaša recenzija ima {brojLajkova} lajkova",
                RelatedEntityId = recenzija.Id
            });
        }

        return (jeLajkovana, brojLajkova);
    }

    public async Task<List<RecenzijaKomentarDTO>> GetKomentariAsync(int recenzijaId)
    {
        var komentari = await Context.RecenzijeKomentari
            .Where(k => k.RecenzijaId == recenzijaId)
            .Include(k => k.Korisnik)
            .OrderByDescending(k => k.DatumKreiranja)
            .ToListAsync();

        return komentari.Select(k => new RecenzijaKomentarDTO
        {
            Id = k.Id,
            KorisnikId = k.KorisnikId,
            Tekst = k.Tekst,
            KorisnikIme = $"{k.Korisnik.Ime} {k.Korisnik.Prezime}".Trim(),
            Datum = k.DatumKreiranja
        }).ToList();
    }

    public async Task<RecenzijaKomentarDTO> DodajKomentarAsync(int recenzijaId, int korisnikId, string tekst)
    {
        if (string.IsNullOrWhiteSpace(tekst))
            throw new UserException("Tekst komentara ne smije biti prazan");

        var recenzija = await Context.Recenzije.FirstOrDefaultAsync(r => r.Id == recenzijaId)
            ?? throw new UserException("Recenzija nije pronađena");

        var komentar = new RecenzijaKomentar
        {
            RecenzijaId = recenzijaId,
            KorisnikId = korisnikId,
            Tekst = tekst.Trim(),
            DatumKreiranja = DateTime.UtcNow
        };
        Context.RecenzijeKomentari.Add(komentar);
        await Context.SaveChangesAsync();

        recenzija.BrojKomentara = await Context.RecenzijeKomentari.CountAsync(k => k.RecenzijaId == recenzijaId);
        await Context.SaveChangesAsync();

        var korisnik = await Context.Korisnici.FirstOrDefaultAsync(k => k.Id == korisnikId);

        if (recenzija.KorisnikId != korisnikId)
        {
            await _obavijestiService.KreirajAsync(new ObavijestInsertRequest
            {
                PrimateljId = recenzija.KorisnikId,
                Tip = "KomentarRecenzije",
                Naslov = "Novi komentar na vašu recenziju",
                Poruka = korisnik != null ? $"{korisnik.Ime} {korisnik.Prezime} je komentarisao vašu recenziju" : "Neko je komentarisao vašu recenziju",
                RelatedEntityId = recenzija.Id
            });
        }

        return new RecenzijaKomentarDTO
        {
            Id = komentar.Id,
            KorisnikId = komentar.KorisnikId,
            Tekst = komentar.Tekst,
            KorisnikIme = korisnik != null ? $"{korisnik.Ime} {korisnik.Prezime}".Trim() : string.Empty,
            Datum = komentar.DatumKreiranja
        };
    }

    public async Task ObrisiKomentarAsync(int komentarId, int korisnikId)
    {
        var komentar = await Context.RecenzijeKomentari.FirstOrDefaultAsync(k => k.Id == komentarId)
            ?? throw new UserException("Komentar nije pronađen");
        if (komentar.KorisnikId != korisnikId)
            throw new UserException("Možete brisati samo vlastite komentare");

        var recenzijaId = komentar.RecenzijaId;
        Context.RecenzijeKomentari.Remove(komentar);
        await Context.SaveChangesAsync();

        var recenzija = await Context.Recenzije.FirstOrDefaultAsync(r => r.Id == recenzijaId);
        if (recenzija != null)
        {
            recenzija.BrojKomentara = await Context.RecenzijeKomentari.CountAsync(k => k.RecenzijaId == recenzijaId);
            await Context.SaveChangesAsync();
        }
    }

    private async Task RecalcDogadjajOcjena(int dogadjajId)
    {
        var dogadjaj = await Context.Dogadjaji.FindAsync(dogadjajId);
        if (dogadjaj == null) return;

        var recenzije = await Context.Recenzije
            .Where(r => r.DogadjajId == dogadjajId && !r.IsHidden)
            .Select(r => r.Ocjena)
            .ToListAsync();

        dogadjaj.BrojOcjena = recenzije.Count;
        dogadjaj.ProsjecnaOcjena = recenzije.Count > 0 ? (decimal)recenzije.Average() : 0m;
        await Context.SaveChangesAsync();
    }
}
