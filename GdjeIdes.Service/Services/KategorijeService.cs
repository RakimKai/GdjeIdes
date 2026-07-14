using GdjeIdes.Model.DTOs;
using GdjeIdes.Model.Models;
using GdjeIdes.Model.Requests;
using GdjeIdes.Model.SearchObjects;
using GdjeIdes.Service.Database;
using GdjeIdes.Service.Interfaces;
using MapsterMapper;
using Microsoft.EntityFrameworkCore;

namespace GdjeIdes.Service.Services;

public class KategorijeService : BaseCRUDService<KategorijaDTO, KategorijeSearchObject, Kategorije, KategorijeUpsertRequest, KategorijeUpsertRequest>, IKategorijeService
{
    public KategorijeService(GdjeIdesContext context, IMapper mapper) : base(context, mapper)
    {
    }

    protected override IQueryable<Kategorije> AddFilter(IQueryable<Kategorije> query, KategorijeSearchObject search)
    {
        if (!string.IsNullOrWhiteSpace(search.Naziv))
            query = query.Where(k => k.Naziv.Contains(search.Naziv));

        if (search.ParentId.HasValue)
            query = query.Where(k => k.ParentId == search.ParentId.Value);

        if (search.SamoRootKategorije == true)
            query = query.Where(k => k.ParentId == null);

        return query;
    }

    protected override IQueryable<Kategorije> AddInclude(IQueryable<Kategorije> query, KategorijeSearchObject search)
    {
        if (search.IncludePodKategorije)
            query = query.Include(k => k.PodKategorije);

        return query;
    }
}
