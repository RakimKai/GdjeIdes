using GdjeIdes.Model.DTOs;
using GdjeIdes.Model.Requests;
using GdjeIdes.Model.SearchObjects;

namespace GdjeIdes.Service.Interfaces;

public interface IDogadjajiService : ICRUDService<DogadjajDTO, DogadjajiSearchObject, DogadjajiInsertRequest, DogadjajiUpdateRequest>
{
    Task<IList<DogadjajDTO>> GetTrendingAsync(int count = 10);
    Task<IList<DogadjajDTO>> GetFeaturedAsync(int count = 5);
    Task IncrementPregledaAsync(int id);
    Task<GdjeIdes.Model.Helpers.PagedResult<DogadjajDTO>> GetMojiPosjeceniAsync(int korisnikId, DogadjajiSearchObject search);
}
