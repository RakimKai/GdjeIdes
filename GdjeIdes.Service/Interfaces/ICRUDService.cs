namespace GdjeIdes.Service.Interfaces;

public interface ICRUDService<TModel, TSearch, TInsert, TUpdate> : IService<TModel, TSearch>
    where TSearch : class
    where TInsert : class
    where TUpdate : class
{
    Task<TModel> InsertAsync(TInsert request);
    Task<TModel> UpdateAsync(int id, TUpdate request);
    Task<TModel> DeleteAsync(int id);
}
