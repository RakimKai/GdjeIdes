using GdjeIdes.Model.SearchObjects;
using GdjeIdes.Service.Database;
using GdjeIdes.Service.Interfaces;
using MapsterMapper;

namespace GdjeIdes.Service.Services;

public abstract class BaseCRUDService<TModel, TSearch, TDbEntity, TInsert, TUpdate>
    : BaseService<TModel, TSearch, TDbEntity>, ICRUDService<TModel, TSearch, TInsert, TUpdate>
    where TModel : class
    where TSearch : BaseSearchObject
    where TDbEntity : class
    where TInsert : class
    where TUpdate : class
{
    protected BaseCRUDService(GdjeIdesContext context, IMapper mapper) : base(context, mapper)
    {
    }

    public virtual async Task<TModel> InsertAsync(TInsert request)
    {
        var entity = Mapper.Map<TDbEntity>(request);

        await BeforeInsertAsync(request, entity);

        await Context.Set<TDbEntity>().AddAsync(entity);
        await Context.SaveChangesAsync();

        await AfterInsertAsync(request, entity);

        return Mapper.Map<TModel>(entity);
    }

    public virtual async Task<TModel> UpdateAsync(int id, TUpdate request)
    {
        var entity = await Context.Set<TDbEntity>().FindAsync(id);

        if (entity == null)
            throw new Exception($"Entity with id {id} not found");

        await BeforeUpdateAsync(id, request, entity);

        Mapper.Map(request, entity);

        await Context.SaveChangesAsync();

        await AfterUpdateAsync(id, request, entity);

        return Mapper.Map<TModel>(entity);
    }

    public virtual async Task<TModel> DeleteAsync(int id)
    {
        var entity = await Context.Set<TDbEntity>().FindAsync(id);

        if (entity == null)
            throw new Exception($"Entity with id {id} not found");

        await BeforeDeleteAsync(id, entity);

        Context.Set<TDbEntity>().Remove(entity);
        await Context.SaveChangesAsync();

        return Mapper.Map<TModel>(entity);
    }

    protected virtual Task BeforeInsertAsync(TInsert request, TDbEntity entity)
    {
        return Task.CompletedTask;
    }

    protected virtual Task AfterInsertAsync(TInsert request, TDbEntity entity)
    {
        return Task.CompletedTask;
    }

    protected virtual Task BeforeUpdateAsync(int id, TUpdate request, TDbEntity entity)
    {
        return Task.CompletedTask;
    }

    protected virtual Task AfterUpdateAsync(int id, TUpdate request, TDbEntity entity)
    {
        return Task.CompletedTask;
    }

    protected virtual Task BeforeDeleteAsync(int id, TDbEntity entity)
    {
        return Task.CompletedTask;
    }
}
