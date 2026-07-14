using GdjeIdes.Model.DTOs;
using GdjeIdes.Model.Models;
using GdjeIdes.Model.Requests;
using GdjeIdes.Model.SearchObjects;
using GdjeIdes.Service.Database;
using GdjeIdes.Service.Interfaces;
using MapsterMapper;

namespace GdjeIdes.Service.Services;

public class OrganizatoriService : BaseCRUDService<OrganizatorDTO, OrganizatoriSearchObject, Organizatori, OrganizatoriUpsertRequest, OrganizatoriUpsertRequest>, IOrganizatoriService
{
    public OrganizatoriService(GdjeIdesContext context, IMapper mapper) : base(context, mapper)
    {
    }

    protected override IQueryable<Organizatori> AddFilter(IQueryable<Organizatori> query, OrganizatoriSearchObject search)
    {
        if (!string.IsNullOrWhiteSpace(search.Naziv))
            query = query.Where(o => o.Naziv.Contains(search.Naziv));

        if (!string.IsNullOrWhiteSpace(search.Grad))
            query = query.Where(o => o.Grad != null && o.Grad.Contains(search.Grad));

        if (search.IsVerifikovan.HasValue)
            query = query.Where(o => o.IsVerifikovan == search.IsVerifikovan.Value);

        if (search.IsTopOrganizator.HasValue)
            query = query.Where(o => o.IsTopOrganizator == search.IsTopOrganizator.Value);

        return query;
    }
}
