using GdjeIdes.Model.DTOs;
using GdjeIdes.Model.Helpers;
using GdjeIdes.Model.Requests;
using GdjeIdes.Model.SearchObjects;

namespace GdjeIdes.Service.Interfaces;

public interface INarudzbeService : IService<NarudzbaDTO, NarudzbeSearchObject>
{
    Task<NarudzbaDTO> KreirajAsync(int korisnikId, NarudzbaInsertRequest request);
    Task<NarudzbaDTO> OznaciPlacenoAsync(int narudzbaId, string? stripeSessionId = null, string? stripePaymentIntentId = null);
    Task<NarudzbaDTO> RefundirajAsync(int narudzbaId);
    Task<NarudzbaDTO> OtkaziAsync(int narudzbaId);
    Task<PagedResult<NarudzbaDTO>> GetByKorisnikAsync(int korisnikId, NarudzbeSearchObject search);
}
