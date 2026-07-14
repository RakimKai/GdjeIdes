using GdjeIdes.Model.DTOs;
using GdjeIdes.Model.Requests;
using GdjeIdes.Model.SearchObjects;

namespace GdjeIdes.Service.Interfaces;

public interface IKorisniciService : ICRUDService<KorisnikDTO, KorisniciSearchObject, KorisniciInsertRequest, KorisniciUpdateRequest>
{
    Task<KorisnikDTO> LoginAsync(LoginRequest request);
    Task<KorisnikDTO> RegisterAsync(KorisniciInsertRequest request);
    Task<KorisnikDTO> PromijeniLozinkuAsync(int id, PromjenaLozinkeRequest request);
    Task<KorisnikDTO> GetProfilAsync(int id);
    Task<KorisnikDTO> AktivirajAsync(int id);
}
