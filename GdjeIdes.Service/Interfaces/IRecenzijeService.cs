using GdjeIdes.Model.DTOs;
using GdjeIdes.Model.Helpers;
using GdjeIdes.Model.Requests;
using GdjeIdes.Model.SearchObjects;

namespace GdjeIdes.Service.Interfaces;

public interface IRecenzijeService : ICRUDService<RecenzijaDTO, RecenzijeSearchObject, RecenzijeInsertRequest, RecenzijeUpdateRequest>
{
    Task<RecenzijaDTO> KreirajZaKorisnikaAsync(int korisnikId, RecenzijeInsertRequest request);
    Task<RecenzijaDTO> LajkajAsync(int recenzijaId, int korisnikId);
    Task<PagedResult<RecenzijaDTO>> GetTrendingAsync(RecenzijeSearchObject search);
    Task<PagedResult<RecenzijaDTO>> GetOdPracenihAsync(int korisnikId, RecenzijeSearchObject search);
    Task<PagedResult<RecenzijaDTO>> GetZaVasAsync(int korisnikId, RecenzijeSearchObject search);
    Task<(bool jeLajkovana, int brojLajkova)> ToggleLajkAsync(int recenzijaId, int korisnikId);
    Task<List<RecenzijaKomentarDTO>> GetKomentariAsync(int recenzijaId);
    Task<RecenzijaKomentarDTO> DodajKomentarAsync(int recenzijaId, int korisnikId, string tekst);
    Task ObrisiKomentarAsync(int komentarId, int korisnikId);
}
