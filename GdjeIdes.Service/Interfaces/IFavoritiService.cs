using GdjeIdes.Model.DTOs;

namespace GdjeIdes.Service.Interfaces;

public interface IFavoritiService
{
    Task<bool> ToggleAsync(int korisnikId, int dogadjajId);
    Task<IList<DogadjajDTO>> GetMojeAsync(int korisnikId);
    Task<bool> IsFavoritAsync(int korisnikId, int dogadjajId);
}
