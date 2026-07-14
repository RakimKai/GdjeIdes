using GdjeIdes.Model.DTOs;
using GdjeIdes.Model.Helpers;
using GdjeIdes.Model.Requests;
using GdjeIdes.Model.SearchObjects;

namespace GdjeIdes.Service.Interfaces;

public interface IPrijaveService : IService<PrijavaDTO, PrijaveSearchObject>
{
    Task<PrijavaDTO> KreirajAsync(int korisnikId, PrijavaInsertRequest request);
    Task<PrijavaDTO> OdobriAsync(int prijavaId, int administratorId);
    Task<PrijavaDTO> OdbijAsync(int prijavaId, int administratorId);
}
