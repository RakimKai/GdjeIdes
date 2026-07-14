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

public class DogadjajiService : BaseCRUDService<DogadjajDTO, DogadjajiSearchObject, Dogadjaji, DogadjajiInsertRequest, DogadjajiUpdateRequest>, IDogadjajiService
{
    private readonly IHttpContextAccessor? _httpContext;

    public DogadjajiService(GdjeIdesContext context, IMapper mapper, IHttpContextAccessor? httpContext = null) : base(context, mapper)
    {
        _httpContext = httpContext;
    }

    private int? CurrentUserId()
    {
        var user = _httpContext?.HttpContext?.User;
        if (user?.Identity?.IsAuthenticated != true) return null;
        var sub = user.FindFirst(ClaimTypes.NameIdentifier)?.Value ?? user.FindFirst("sub")?.Value;
        return int.TryParse(sub, out var id) ? id : null;
    }

    private async Task PopulateFavoritiAsync(IEnumerable<DogadjajDTO> dtos)
    {
        var uid = CurrentUserId();
        if (uid == null) return;
        var ids = dtos.Select(d => d.Id).ToList();
        if (ids.Count == 0) return;
        var favIds = await Context.Favoriti
            .Where(f => f.KorisnikId == uid.Value && ids.Contains(f.DogadjajId))
            .Select(f => f.DogadjajId)
            .ToListAsync();
        var set = favIds.ToHashSet();
        foreach (var d in dtos)
            d.JeFavorit = set.Contains(d.Id);
    }

    public override async Task<PagedResult<DogadjajDTO>> GetAsync(DogadjajiSearchObject search)
    {
        var result = await base.GetAsync(search);
        if (search.IncludeKategorije || search.IncludeIzvodjaci)
        {
            var ids = result.Results.Select(r => r.Id).ToList();
            if (ids.Count > 0)
            {
                var entities = await Context.Dogadjaji
                    .Include(d => d.DogadjajiKategorije).ThenInclude(dk => dk.Kategorija)
                    .Include(d => d.DogadjajiIzvodjaci).ThenInclude(di => di.Izvodjac)
                    .Where(d => ids.Contains(d.Id))
                    .ToListAsync();
                foreach (var dto in result.Results)
                {
                    var e = entities.FirstOrDefault(x => x.Id == dto.Id);
                    if (e == null) continue;
                    if (search.IncludeKategorije)
                        dto.Kategorije = e.DogadjajiKategorije.Select(dk => Mapper.Map<KategorijaDTO>(dk.Kategorija)).ToList();
                    if (search.IncludeIzvodjaci)
                        dto.Izvodjaci = e.DogadjajiIzvodjaci.Select(di => Mapper.Map<IzvodjacDTO>(di.Izvodjac)).ToList();
                }
            }
        }
        await PopulateFavoritiAsync(result.Results);
        return result;
    }

    protected override IQueryable<Dogadjaji> AddFilter(IQueryable<Dogadjaji> query, DogadjajiSearchObject search)
    {
        if (!string.IsNullOrWhiteSpace(search.Naziv))
            query = query.Where(d => d.Naziv.Contains(search.Naziv));

        if (search.KategorijaId.HasValue)
            query = query.Where(d => d.DogadjajiKategorije.Any(dk => dk.KategorijaId == search.KategorijaId.Value));

        if (search.MjestoId.HasValue)
            query = query.Where(d => d.MjestoId == search.MjestoId.Value);

        if (search.OrganizatorId.HasValue)
            query = query.Where(d => d.OrganizatorId == search.OrganizatorId.Value);

        if (search.IzvodjacId.HasValue)
            query = query.Where(d => d.DogadjajiIzvodjaci.Any(di => di.IzvodjacId == search.IzvodjacId.Value));

        if (!string.IsNullOrWhiteSpace(search.Grad))
            query = query.Where(d => d.Mjesto.Grad.Contains(search.Grad));

        if (search.DatumOd.HasValue)
            query = query.Where(d => d.Datum >= search.DatumOd.Value);

        if (search.DatumDo.HasValue)
            query = query.Where(d => d.Datum <= search.DatumDo.Value);

        if (search.CijenaOd.HasValue)
            query = query.Where(d => d.MinCijena >= search.CijenaOd.Value);

        if (search.CijenaDo.HasValue)
            query = query.Where(d => d.MaxCijena <= search.CijenaDo.Value);

        if (!string.IsNullOrWhiteSpace(search.Status))
            query = query.Where(d => d.Status == search.Status);

        if (search.IsFeatured.HasValue)
            query = query.Where(d => d.IsFeatured == search.IsFeatured.Value);

        if (search.PosjeceniOd.HasValue)
        {
            var uid = search.PosjeceniOd.Value;
            var now = DateTime.Now;
            query = query.Where(d => d.TipoviKarata.Any(t => t.NarudzbeStavke.Any(ns =>
                ns.Narudzba.KorisnikId == uid && ns.Narudzba.Status == "Paid")) && d.Datum < now);
        }

        // Ordering — podržava i SortBy (mobile) i OrderBy (admin)
        if (!string.IsNullOrWhiteSpace(search.SortBy))
        {
            query = search.SortBy.ToLowerInvariant() switch
            {
                "datum-asc" => query.OrderBy(d => d.Datum),
                "datum-desc" => query.OrderByDescending(d => d.Datum),
                "cijena-asc" => query.OrderBy(d => d.MinCijena),
                "cijena-desc" => query.OrderByDescending(d => d.MinCijena),
                "popularnost" => query.OrderByDescending(d => d.BrojProdanihKarata).ThenByDescending(d => d.BrojPregleda),
                _ => query.OrderByDescending(d => d.DatumKreiranja)
            };
        }
        else
        {
            query = search.OrderBy switch
            {
                "Datum" => search.OrderDescending ? query.OrderByDescending(d => d.Datum) : query.OrderBy(d => d.Datum),
                "Cijena" => search.OrderDescending ? query.OrderByDescending(d => d.MinCijena) : query.OrderBy(d => d.MinCijena),
                "Popularnost" => search.OrderDescending ? query.OrderByDescending(d => d.BrojProdanihKarata) : query.OrderBy(d => d.BrojProdanihKarata),
                _ => query.OrderByDescending(d => d.DatumKreiranja)
            };
        }

        return query;
    }

    protected override IQueryable<Dogadjaji> AddInclude(IQueryable<Dogadjaji> query, DogadjajiSearchObject search)
    {
        if (search.IncludeMjesto)
            query = query.Include(d => d.Mjesto);

        if (search.IncludeOrganizator)
            query = query.Include(d => d.Organizator);

        if (search.IncludeKategorije)
            query = query.Include(d => d.DogadjajiKategorije).ThenInclude(dk => dk.Kategorija);

        if (search.IncludeIzvodjaci)
            query = query.Include(d => d.DogadjajiIzvodjaci).ThenInclude(di => di.Izvodjac);

        return query;
    }

    public override async Task<DogadjajDTO> GetByIdAsync(int id)
    {
        var entity = await Context.Dogadjaji
            .Include(d => d.Mjesto)
            .Include(d => d.Organizator)
            .Include(d => d.DogadjajiKategorije).ThenInclude(dk => dk.Kategorija)
            .Include(d => d.DogadjajiIzvodjaci).ThenInclude(di => di.Izvodjac)
            .FirstOrDefaultAsync(d => d.Id == id);

        if (entity == null)
            throw new UserException("Događaj nije pronađen");

        var dto = Mapper.Map<DogadjajDTO>(entity);
        dto.Kategorije = entity.DogadjajiKategorije.Select(dk => Mapper.Map<KategorijaDTO>(dk.Kategorija)).ToList();
        dto.Izvodjaci = entity.DogadjajiIzvodjaci.Select(di => Mapper.Map<IzvodjacDTO>(di.Izvodjac)).ToList();

        await PopulateFavoritiAsync(new[] { dto });
        return dto;
    }

    public async Task<IList<DogadjajDTO>> GetTrendingAsync(int count = 10)
    {
        var dogadjaji = await Context.Dogadjaji
            .Include(d => d.Mjesto)
            .Include(d => d.Organizator)
            .Where(d => d.Status == "Aktivan" && d.Datum >= DateTime.Now)
            .OrderByDescending(d => d.BrojProdanihKarata)
            .ThenByDescending(d => d.BrojPregleda)
            .Take(count)
            .ToListAsync();

        var dtos = Mapper.Map<List<DogadjajDTO>>(dogadjaji);
        await PopulateFavoritiAsync(dtos);
        return dtos;
    }

    public async Task<IList<DogadjajDTO>> GetFeaturedAsync(int count = 5)
    {
        var dogadjaji = await Context.Dogadjaji
            .Include(d => d.Mjesto)
            .Include(d => d.Organizator)
            .Where(d => d.IsFeatured && d.Status == "Aktivan" && d.Datum >= DateTime.Now)
            .OrderBy(d => d.Datum)
            .Take(count)
            .ToListAsync();

        var dtos = Mapper.Map<List<DogadjajDTO>>(dogadjaji);
        await PopulateFavoritiAsync(dtos);
        return dtos;
    }

    public async Task<PagedResult<DogadjajDTO>> GetMojiPosjeceniAsync(int korisnikId, DogadjajiSearchObject search)
    {
        search.PosjeceniOd = korisnikId;
        if (string.IsNullOrWhiteSpace(search.SortBy) && string.IsNullOrWhiteSpace(search.OrderBy))
            search.SortBy = "datum-desc";
        search.IncludeMjesto = true;
        search.IncludeOrganizator = true;
        var res = await GetAsync(search);
        var ocijenjeniIds = await Context.Recenzije
            .Where(r => r.KorisnikId == korisnikId)
            .Select(r => r.DogadjajId)
            .ToListAsync();
        var filtered = res.Results.Where(d => !ocijenjeniIds.Contains(d.Id)).ToList();
        res.Results = filtered;
        res.Count = filtered.Count;
        return res;
    }

    public async Task IncrementPregledaAsync(int id)
    {
        var dogadjaj = await Context.Dogadjaji.FindAsync(id);
        if (dogadjaj != null)
        {
            dogadjaj.BrojPregleda++;
            await Context.SaveChangesAsync();
        }
    }

    protected override async Task BeforeInsertAsync(DogadjajiInsertRequest request, Dogadjaji entity)
    {
        entity.DatumKreiranja = DateTime.Now;
        entity.Status = string.IsNullOrWhiteSpace(request.Status) ? "Aktivan" : request.Status;
    }

    protected override async Task AfterInsertAsync(DogadjajiInsertRequest request, Dogadjaji entity)
    {
        // Add categories
        if (request.KategorijeIds != null && request.KategorijeIds.Any())
        {
            foreach (var kategorijaId in request.KategorijeIds)
            {
                await Context.DogadjajiKategorije.AddAsync(new DogadjajiKategorije
                {
                    DogadjajId = entity.Id,
                    KategorijaId = kategorijaId
                });
            }
        }

        // Add performers (IzvodjaciIds or LineupIzvodjaci alias)
        var lineupInsert = request.IzvodjaciIds ?? request.LineupIzvodjaci;
        if (lineupInsert != null && lineupInsert.Any())
        {
            foreach (var izvodjacId in lineupInsert)
            {
                await Context.DogadjajiIzvodjaci.AddAsync(new DogadjajiIzvodjaci
                {
                    DogadjajId = entity.Id,
                    IzvodjacId = izvodjacId
                });
            }
        }

        await Context.SaveChangesAsync();
    }

    protected override async Task BeforeDeleteAsync(int id, Dogadjaji entity)
    {
        // Provjeri da li postoje kupljene karte za ovaj događaj
        var imaKarata = await Context.Karte
            .AnyAsync(k => k.NarudzbaStavka.TipKarte.DogadjajId == id);

        if (imaKarata)
            throw new UserException("Ne možete obrisati događaj koji ima kupljene karte");

        // Uklanjanje povezanih zapisa (junction tabele su Cascade, ali eksplicitno je sigurnije)
        var kategorije = await Context.DogadjajiKategorije.Where(dk => dk.DogadjajId == id).ToListAsync();
        Context.DogadjajiKategorije.RemoveRange(kategorije);

        var izvodjaci = await Context.DogadjajiIzvodjaci.Where(di => di.DogadjajId == id).ToListAsync();
        Context.DogadjajiIzvodjaci.RemoveRange(izvodjaci);

        // TipoviKarata će biti obrisan cascade preko FK Dogadjaj → TipoviKarata
        // Ako postoje NarudzbeStavke koje referenciraju te tipove (bez Karti - npr. Pending narudžbe bez plaćanja),
        // FK Restrict bi ih blokirao. Zato eksplicitno provjeravamo stavke:
        var imaStavki = await Context.NarudzbeStavke
            .AnyAsync(ns => ns.TipKarte.DogadjajId == id);
        if (imaStavki)
            throw new UserException("Ne možete obrisati događaj koji ima narudžbe");
    }

    protected override async Task BeforeUpdateAsync(int id, DogadjajiUpdateRequest request, Dogadjaji entity)
    {
        // Update categories if provided
        if (request.KategorijeIds != null)
        {
            var existingKategorije = await Context.DogadjajiKategorije
                .Where(dk => dk.DogadjajId == id)
                .ToListAsync();

            Context.DogadjajiKategorije.RemoveRange(existingKategorije);

            foreach (var kategorijaId in request.KategorijeIds)
            {
                await Context.DogadjajiKategorije.AddAsync(new DogadjajiKategorije
                {
                    DogadjajId = id,
                    KategorijaId = kategorijaId
                });
            }
        }

        // Update performers if provided (IzvodjaciIds or LineupIzvodjaci alias)
        var lineupUpdate = request.IzvodjaciIds ?? request.LineupIzvodjaci;
        if (lineupUpdate != null)
        {
            var existingIzvodjaci = await Context.DogadjajiIzvodjaci
                .Where(di => di.DogadjajId == id)
                .ToListAsync();

            Context.DogadjajiIzvodjaci.RemoveRange(existingIzvodjaci);

            foreach (var izvodjacId in lineupUpdate)
            {
                await Context.DogadjajiIzvodjaci.AddAsync(new DogadjajiIzvodjaci
                {
                    DogadjajId = id,
                    IzvodjacId = izvodjacId
                });
            }
        }
    }
}
