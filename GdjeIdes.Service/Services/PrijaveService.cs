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

public class PrijaveService : BaseService<PrijavaDTO, PrijaveSearchObject, Prijave>, IPrijaveService
{
    public PrijaveService(GdjeIdesContext context, IMapper mapper) : base(context, mapper) { }

    protected override IQueryable<Prijave> AddFilter(IQueryable<Prijave> query, PrijaveSearchObject search)
    {
        if (search.PrijavioId.HasValue)
            query = query.Where(p => p.PrijavioId == search.PrijavioId.Value);
        if (search.RecenzijaId.HasValue)
            query = query.Where(p => p.RecenzijaId == search.RecenzijaId.Value);
        if (!string.IsNullOrWhiteSpace(search.Status))
            query = query.Where(p => p.Status == search.Status);
        if (!string.IsNullOrWhiteSpace(search.Razlog))
            query = query.Where(p => p.Razlog == search.Razlog);
        return query.OrderByDescending(p => p.DatumPrijave);
    }

    protected override IQueryable<Prijave> AddInclude(IQueryable<Prijave> query, PrijaveSearchObject search)
    {
        if (search.IncludeDetalji)
        {
            query = query
                .Include(p => p.Prijavio)
                .Include(p => p.Recenzija).ThenInclude(r => r.Korisnik)
                .Include(p => p.Recenzija).ThenInclude(r => r.Dogadjaj);
        }
        return query;
    }

    public async Task<PrijavaDTO> KreirajAsync(int korisnikId, PrijavaInsertRequest request)
    {
        var recenzija = await Context.Recenzije.FindAsync(request.RecenzijaId)
            ?? throw new UserException("Recenzija ne postoji");

        if (recenzija.KorisnikId == korisnikId)
            throw new UserException("Ne možete prijaviti vlastitu recenziju");

        if (await Context.Prijave.AnyAsync(p => p.RecenzijaId == request.RecenzijaId
                                                && p.PrijavioId == korisnikId
                                                && p.Status == "NaCekanju"))
            throw new UserException("Već ste prijavili ovu recenziju");

        var prijava = new Prijave
        {
            PrijavioId = korisnikId,
            RecenzijaId = request.RecenzijaId,
            Razlog = request.Razlog,
            Opis = request.Opis,
            Status = "NaCekanju",
            DatumPrijave = DateTime.UtcNow
        };

        Context.Prijave.Add(prijava);
        await Context.SaveChangesAsync();
        return Mapper.Map<PrijavaDTO>(prijava);
    }

    public async Task<PrijavaDTO> OdobriAsync(int prijavaId, int administratorId)
    {
        var prijava = await LoadPendingPrijava(prijavaId);
        prijava.Status = "Odobreno";
        prijava.ObradioId = administratorId;
        prijava.DatumObrade = DateTime.UtcNow;

        var recenzija = await Context.Recenzije.FindAsync(prijava.RecenzijaId);
        if (recenzija != null)
            recenzija.IsHidden = true;

        await Context.SaveChangesAsync();
        return Mapper.Map<PrijavaDTO>(prijava);
    }

    public async Task<PrijavaDTO> OdbijAsync(int prijavaId, int administratorId)
    {
        var prijava = await LoadPendingPrijava(prijavaId);
        prijava.Status = "Odbijeno";
        prijava.ObradioId = administratorId;
        prijava.DatumObrade = DateTime.UtcNow;
        await Context.SaveChangesAsync();
        return Mapper.Map<PrijavaDTO>(prijava);
    }

    private async Task<Prijave> LoadPendingPrijava(int prijavaId)
    {
        var prijava = await Context.Prijave.FindAsync(prijavaId)
            ?? throw new UserException("Prijava nije pronađena");
        if (prijava.Status != "NaCekanju")
            throw new UserException($"Prijava je već obrađena (status: {prijava.Status})");
        return prijava;
    }
}
