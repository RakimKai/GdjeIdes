using GdjeIdes.Model.DTOs;
using GdjeIdes.Model.Helpers;
using GdjeIdes.Model.SearchObjects;

namespace GdjeIdes.Service.Interfaces;

public interface IKarteService : IService<KartaDTO, KarteSearchObject>
{
    Task<KartaValidationDTO> ValidirajAsync(string qrKod);
    Task<KartaValidationDTO> OznaciKoristenuAsync(string qrKod);
    Task<PagedResult<KartaDTO>> GetByKorisnikAsync(int korisnikId, KarteSearchObject search);
}
