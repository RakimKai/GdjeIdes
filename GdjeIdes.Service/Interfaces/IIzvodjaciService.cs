using GdjeIdes.Model.DTOs;
using GdjeIdes.Model.Requests;
using GdjeIdes.Model.SearchObjects;

namespace GdjeIdes.Service.Interfaces;

public interface IIzvodjaciService : ICRUDService<IzvodjacDTO, IzvodjaciSearchObject, IzvodjaciUpsertRequest, IzvodjaciUpsertRequest>
{
    Task<IList<IzvodjacDTO>> GetTrendingAsync(int count = 10);
}
