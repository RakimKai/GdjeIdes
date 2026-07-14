using GdjeIdes.Model.DTOs;
using GdjeIdes.Model.Requests;
using GdjeIdes.Model.SearchObjects;

namespace GdjeIdes.Service.Interfaces;

public interface IKategorijeService : ICRUDService<KategorijaDTO, KategorijeSearchObject, KategorijeUpsertRequest, KategorijeUpsertRequest>
{
}
