using GdjeIdes.Model.DTOs;
using GdjeIdes.Model.Helpers;
using GdjeIdes.Model.Requests;
using GdjeIdes.Model.SearchObjects;

namespace GdjeIdes.Service.Interfaces;

public interface IObavijestiService : IService<ObavijestDTO, ObavijestiSearchObject>
{
    Task<ObavijestDTO> KreirajAsync(ObavijestInsertRequest request);
    Task<ObavijestDTO> OznaciProcitanoAsync(int id);
    Task OznaciSveProcitanoAsync(int primateljId);
    Task<int> BrojNeprocitanihAsync(int primateljId);
    Task<PagedResult<ObavijestDTO>> GetForKorisnikAsync(int primateljId, ObavijestiSearchObject search);
}
