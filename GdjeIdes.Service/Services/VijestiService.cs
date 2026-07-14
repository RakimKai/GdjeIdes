using GdjeIdes.Model.DTOs;
using GdjeIdes.Model.Exceptions;
using GdjeIdes.Model.Models;
using GdjeIdes.Model.Requests;
using GdjeIdes.Model.SearchObjects;
using GdjeIdes.Service.Database;
using GdjeIdes.Service.Interfaces;
using MapsterMapper;
using Microsoft.EntityFrameworkCore;

namespace GdjeIdes.Service.Services;

public class VijestiService : BaseCRUDService<VijestDTO, VijestiSearchObject, Vijesti, VijestiUpsertRequest, VijestiUpsertRequest>, IVijestiService
{
    public VijestiService(GdjeIdesContext context, IMapper mapper) : base(context, mapper) { }

    protected override IQueryable<Vijesti> AddFilter(IQueryable<Vijesti> query, VijestiSearchObject search)
    {
        if (!string.IsNullOrWhiteSpace(search.Naslov))
            query = query.Where(v => v.Naslov.Contains(search.Naslov));
        if (!string.IsNullOrWhiteSpace(search.Status))
            query = query.Where(v => v.Status == search.Status);
        if (search.AutorId.HasValue)
            query = query.Where(v => v.AutorId == search.AutorId.Value);
        return query.OrderByDescending(v => v.DatumObjave);
    }

    protected override IQueryable<Vijesti> AddInclude(IQueryable<Vijesti> query, VijestiSearchObject search)
    {
        if (search.IncludeAutor)
            query = query.Include(v => v.Autor);
        return query;
    }

    public async Task<VijestDTO> KreirajZaAutoraAsync(int autorId, VijestiUpsertRequest request)
    {
        if (!await Context.Korisnici.AnyAsync(k => k.Id == autorId))
            throw new UserException("Autor ne postoji");

        var vijest = new Vijesti
        {
            Naslov = request.Naslov,
            KratakOpis = request.KratakOpis,
            Sadrzaj = request.Sadrzaj,
            FeaturedSlika = request.FeaturedSlika,
            SlikaPath = request.SlikaPath,
            Status = request.Status,
            DatumObjave = DateTime.UtcNow,
            AutorId = autorId
        };
        Context.Vijesti.Add(vijest);
        await Context.SaveChangesAsync();
        return Mapper.Map<VijestDTO>(vijest);
    }
}
