using GdjeIdes.Model.DTOs;
using GdjeIdes.Model.Requests;
using GdjeIdes.Model.SearchObjects;

namespace GdjeIdes.Service.Interfaces;

public interface ITipoviKarataService : ICRUDService<TipKarteDTO, TipoviKarataSearchObject, TipoviKarataUpsertRequest, TipoviKarataUpsertRequest>
{
    Task<IList<TipKarteDTO>> GetByDogadjajAsync(int dogadjajId);
}
