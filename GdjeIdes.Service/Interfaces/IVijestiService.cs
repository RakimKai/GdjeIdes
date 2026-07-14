using GdjeIdes.Model.DTOs;
using GdjeIdes.Model.Requests;
using GdjeIdes.Model.SearchObjects;

namespace GdjeIdes.Service.Interfaces;

public interface IVijestiService : ICRUDService<VijestDTO, VijestiSearchObject, VijestiUpsertRequest, VijestiUpsertRequest>
{
    Task<VijestDTO> KreirajZaAutoraAsync(int autorId, VijestiUpsertRequest request);
}
