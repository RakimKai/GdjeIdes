using GdjeIdes.Model.DTOs;
using GdjeIdes.Model.Helpers;
using GdjeIdes.Model.SearchObjects;

namespace GdjeIdes.Service.Interfaces;

public interface IPratiteljiService
{
    // Korisnik prati korisnika
    Task PratiKorisnikaAsync(int korisnikId, int ciljaniKorisnikId);
    Task OtpratiKorisnikaAsync(int korisnikId, int ciljaniKorisnikId);
    Task<PagedResult<PratiteljKorisnikDTO>> GetMojiPratiteljiAsync(int korisnikId, PratiteljiSearchObject search);
    Task<PagedResult<PratiteljKorisnikDTO>> GetKogaPratimAsync(int korisnikId, PratiteljiSearchObject search);

    // Izvodjac
    Task PratiIzvodjacaAsync(int korisnikId, int izvodjacId);
    Task OtpratiIzvodjacaAsync(int korisnikId, int izvodjacId);
    Task<IList<PratiteljIzvodjacaDTO>> GetPraceniIzvodjaciAsync(int korisnikId);

    // Organizator
    Task PratiOrganizatoraAsync(int korisnikId, int organizatorId);
    Task OtpratiOrganizatoraAsync(int korisnikId, int organizatorId);
    Task<IList<PratiteljOrganizatoraDTO>> GetPraceniOrganizatoriAsync(int korisnikId);

    // IsFollowing checks
    Task<bool> PratimIzvodjacaAsync(int korisnikId, int izvodjacId);
    Task<bool> PratimOrganizatoraAsync(int korisnikId, int organizatorId);

    // Feed
    Task<PagedResult<DogadjajDTO>> GetFeedAsync(int korisnikId, int page = 1, int pageSize = 20);
}
