using GdjeIdes.Model.DTOs;
using GdjeIdes.Model.Exceptions;
using GdjeIdes.Model.Helpers;
using GdjeIdes.Model.Models;
using GdjeIdes.Model.Requests;
using GdjeIdes.Model.SearchObjects;
using GdjeIdes.Service.Database;
using GdjeIdes.Service.Interfaces;
using MapsterMapper;
using Microsoft.EntityFrameworkCore;

namespace GdjeIdes.Service.Services;

public class PratiteljiService : IPratiteljiService
{
    private readonly GdjeIdesContext _context;
    private readonly IMapper _mapper;
    private readonly IObavijestiService _obavijestiService;

    public PratiteljiService(GdjeIdesContext context, IMapper mapper, IObavijestiService obavijestiService)
    {
        _context = context;
        _mapper = mapper;
        _obavijestiService = obavijestiService;
    }

    // ===== Korisnik =====
    public async Task PratiKorisnikaAsync(int korisnikId, int ciljaniKorisnikId)
    {
        if (korisnikId == ciljaniKorisnikId)
            throw new UserException("Ne možete pratiti sami sebe");

        if (!await _context.Korisnici.AnyAsync(k => k.Id == ciljaniKorisnikId))
            throw new UserException("Korisnik kojeg pratite ne postoji");

        if (await _context.Pratitelji.AnyAsync(p => p.KorisnikId == ciljaniKorisnikId && p.PratiteljId == korisnikId))
            return;

        _context.Pratitelji.Add(new Pratitelji
        {
            KorisnikId = ciljaniKorisnikId,
            PratiteljId = korisnikId,
            DatumPracenja = DateTime.UtcNow
        });
        await _context.SaveChangesAsync();

        await _obavijestiService.KreirajAsync(new ObavijestInsertRequest
        {
            PrimateljId = ciljaniKorisnikId,
            Tip = "NoviPratitelj",
            Naslov = "Imate novog pratitelja",
            RelatedEntityId = korisnikId
        });
    }

    public async Task OtpratiKorisnikaAsync(int korisnikId, int ciljaniKorisnikId)
    {
        var rel = await _context.Pratitelji
            .FirstOrDefaultAsync(p => p.KorisnikId == ciljaniKorisnikId && p.PratiteljId == korisnikId);
        if (rel == null) return;
        _context.Pratitelji.Remove(rel);
        await _context.SaveChangesAsync();
    }

    public async Task<PagedResult<PratiteljKorisnikDTO>> GetMojiPratiteljiAsync(int korisnikId, PratiteljiSearchObject search)
    {
        // Pratitelji = oni koji prate mene
        var query = _context.Pratitelji
            .Include(p => p.Pratitelj)
            .Where(p => p.KorisnikId == korisnikId)
            .OrderByDescending(p => p.DatumPracenja);

        return await PaginatePratitelji(query, search);
    }

    public async Task<PagedResult<PratiteljKorisnikDTO>> GetKogaPratimAsync(int korisnikId, PratiteljiSearchObject search)
    {
        var query = _context.Pratitelji
            .Include(p => p.Korisnik)
            .Where(p => p.PratiteljId == korisnikId)
            .OrderByDescending(p => p.DatumPracenja);

        return await PaginatePratitelji(query, search);
    }

    private async Task<PagedResult<PratiteljKorisnikDTO>> PaginatePratitelji(IQueryable<Pratitelji> query, PratiteljiSearchObject search)
    {
        var count = await query.CountAsync();
        if (search.Page.HasValue && search.PageSize.HasValue)
            query = query.Skip((search.Page.Value - 1) * search.PageSize.Value).Take(search.PageSize.Value);
        var list = await query.ToListAsync();
        return new PagedResult<PratiteljKorisnikDTO>
        {
            Count = count,
            Results = _mapper.Map<List<PratiteljKorisnikDTO>>(list)
        };
    }

    // ===== Izvodjac =====
    public async Task PratiIzvodjacaAsync(int korisnikId, int izvodjacId)
    {
        var izvodjac = await _context.Izvodjaci.FindAsync(izvodjacId)
            ?? throw new UserException("Izvođač ne postoji");

        if (await _context.PratiteljiIzvodjaca.AnyAsync(p => p.KorisnikId == korisnikId && p.IzvodjacId == izvodjacId))
            return;

        _context.PratiteljiIzvodjaca.Add(new PratiteljIzvodjaca
        {
            KorisnikId = korisnikId,
            IzvodjacId = izvodjacId,
            DatumPracenja = DateTime.UtcNow
        });
        izvodjac.BrojPratitelja += 1;
        await _context.SaveChangesAsync();
    }

    public async Task OtpratiIzvodjacaAsync(int korisnikId, int izvodjacId)
    {
        var rel = await _context.PratiteljiIzvodjaca
            .FirstOrDefaultAsync(p => p.KorisnikId == korisnikId && p.IzvodjacId == izvodjacId);
        if (rel == null) return;

        var izvodjac = await _context.Izvodjaci.FindAsync(izvodjacId);
        if (izvodjac != null) izvodjac.BrojPratitelja = Math.Max(0, izvodjac.BrojPratitelja - 1);

        _context.PratiteljiIzvodjaca.Remove(rel);
        await _context.SaveChangesAsync();
    }

    public async Task<IList<PratiteljIzvodjacaDTO>> GetPraceniIzvodjaciAsync(int korisnikId)
    {
        var list = await _context.PratiteljiIzvodjaca
            .Include(p => p.Izvodjac)
            .Where(p => p.KorisnikId == korisnikId)
            .OrderByDescending(p => p.DatumPracenja)
            .ToListAsync();
        return _mapper.Map<List<PratiteljIzvodjacaDTO>>(list);
    }

    // ===== Organizator =====
    public async Task PratiOrganizatoraAsync(int korisnikId, int organizatorId)
    {
        var org = await _context.Organizatori.FindAsync(organizatorId)
            ?? throw new UserException("Organizator ne postoji");

        if (await _context.PratiteljiOrganizatora.AnyAsync(p => p.KorisnikId == korisnikId && p.OrganizatorId == organizatorId))
            return;

        _context.PratiteljiOrganizatora.Add(new PratiteljOrganizatora
        {
            KorisnikId = korisnikId,
            OrganizatorId = organizatorId,
            DatumPracenja = DateTime.UtcNow
        });
        org.BrojPratitelja += 1;
        await _context.SaveChangesAsync();
    }

    public async Task OtpratiOrganizatoraAsync(int korisnikId, int organizatorId)
    {
        var rel = await _context.PratiteljiOrganizatora
            .FirstOrDefaultAsync(p => p.KorisnikId == korisnikId && p.OrganizatorId == organizatorId);
        if (rel == null) return;

        var org = await _context.Organizatori.FindAsync(organizatorId);
        if (org != null) org.BrojPratitelja = Math.Max(0, org.BrojPratitelja - 1);

        _context.PratiteljiOrganizatora.Remove(rel);
        await _context.SaveChangesAsync();
    }

    public async Task<IList<PratiteljOrganizatoraDTO>> GetPraceniOrganizatoriAsync(int korisnikId)
    {
        var list = await _context.PratiteljiOrganizatora
            .Include(p => p.Organizator)
            .Where(p => p.KorisnikId == korisnikId)
            .OrderByDescending(p => p.DatumPracenja)
            .ToListAsync();
        return _mapper.Map<List<PratiteljOrganizatoraDTO>>(list);
    }

    public async Task<bool> PratimIzvodjacaAsync(int korisnikId, int izvodjacId)
        => await _context.PratiteljiIzvodjaca.AnyAsync(p => p.KorisnikId == korisnikId && p.IzvodjacId == izvodjacId);

    public async Task<bool> PratimOrganizatoraAsync(int korisnikId, int organizatorId)
        => await _context.PratiteljiOrganizatora.AnyAsync(p => p.KorisnikId == korisnikId && p.OrganizatorId == organizatorId);

    // ===== Feed =====
    public async Task<PagedResult<DogadjajDTO>> GetFeedAsync(int korisnikId, int page = 1, int pageSize = 20)
    {
        var izvodjaciIds = await _context.PratiteljiIzvodjaca
            .Where(p => p.KorisnikId == korisnikId).Select(p => p.IzvodjacId).ToListAsync();
        var organizatoriIds = await _context.PratiteljiOrganizatora
            .Where(p => p.KorisnikId == korisnikId).Select(p => p.OrganizatorId).ToListAsync();

        var query = _context.Dogadjaji
            .Where(d => d.Datum >= DateTime.UtcNow.Date
                       && (organizatoriIds.Contains(d.OrganizatorId)
                           || d.DogadjajiIzvodjaci.Any(di => izvodjaciIds.Contains(di.IzvodjacId))))
            .Include(d => d.Mjesto)
            .Include(d => d.Organizator)
            .OrderBy(d => d.Datum);

        var count = await query.CountAsync();
        var list = await query.Skip((page - 1) * pageSize).Take(pageSize).ToListAsync();

        return new PagedResult<DogadjajDTO>
        {
            Count = count,
            Results = _mapper.Map<List<DogadjajDTO>>(list)
        };
    }
}
