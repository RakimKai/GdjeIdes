using GdjeIdes.Model.Helpers;
using GdjeIdes.Model.SearchObjects;
using GdjeIdes.Service.Database;
using GdjeIdes.Service.Interfaces;
using MapsterMapper;
using Microsoft.EntityFrameworkCore;

namespace GdjeIdes.Service.Services;

public abstract class BaseService<TModel, TSearch, TDbEntity> : IService<TModel, TSearch>
    where TModel : class
    where TSearch : BaseSearchObject
    where TDbEntity : class
{
    protected readonly GdjeIdesContext Context;
    protected readonly IMapper Mapper;

    protected BaseService(GdjeIdesContext context, IMapper mapper)
    {
        Context = context;
        Mapper = mapper;
    }

    public virtual async Task<PagedResult<TModel>> GetAsync(TSearch search)
    {
        var query = Context.Set<TDbEntity>().AsQueryable();

        query = AddFilter(query, search);
        query = AddInclude(query, search);

        int count = await query.CountAsync();

        if (search.Page.HasValue && search.PageSize.HasValue)
        {
            query = query.Skip((search.Page.Value - 1) * search.PageSize.Value)
                         .Take(search.PageSize.Value);
        }

        var list = await query.ToListAsync();

        return new PagedResult<TModel>
        {
            Count = count,
            Results = Mapper.Map<List<TModel>>(list)
        };
    }

    public virtual async Task<TModel> GetByIdAsync(int id)
    {
        var entity = await Context.Set<TDbEntity>().FindAsync(id);

        if (entity == null)
            throw new Exception($"Entity with id {id} not found");

        return Mapper.Map<TModel>(entity);
    }

    protected virtual IQueryable<TDbEntity> AddFilter(IQueryable<TDbEntity> query, TSearch search)
    {
        return query;
    }

    protected virtual IQueryable<TDbEntity> AddInclude(IQueryable<TDbEntity> query, TSearch search)
    {
        return query;
    }
}
