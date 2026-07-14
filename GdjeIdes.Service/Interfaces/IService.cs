using GdjeIdes.Model.Helpers;

namespace GdjeIdes.Service.Interfaces;

public interface IService<TModel, TSearch> where TSearch : class
{
    Task<PagedResult<TModel>> GetAsync(TSearch search);
    Task<TModel> GetByIdAsync(int id);
}
