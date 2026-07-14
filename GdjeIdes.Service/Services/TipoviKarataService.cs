using GdjeIdes.Model.DTOs;
using GdjeIdes.Model.Exceptions;
using GdjeIdes.Model.Models;
using GdjeIdes.Model.Requests;
using GdjeIdes.Model.SearchObjects;
using GdjeIdes.Service.Database;
using GdjeIdes.Service.Interfaces;
using MapsterMapper;
using Microsoft.EntityFrameworkCore;

namespace GdjeIdes.Service.Services;

public class TipoviKarataService : BaseCRUDService<TipKarteDTO, TipoviKarataSearchObject, TipoviKarata, TipoviKarataUpsertRequest, TipoviKarataUpsertRequest>, ITipoviKarataService
{
    public TipoviKarataService(GdjeIdesContext context, IMapper mapper) : base(context, mapper) { }

    protected override IQueryable<TipoviKarata> AddFilter(IQueryable<TipoviKarata> query, TipoviKarataSearchObject search)
    {
        if (search.DogadjajId.HasValue)
            query = query.Where(t => t.DogadjajId == search.DogadjajId.Value);

        if (!string.IsNullOrWhiteSpace(search.Naziv))
            query = query.Where(t => t.Naziv.Contains(search.Naziv));

        if (search.SamoDostupne == true)
            query = query.Where(t => t.UkupnoKarata - t.ProdanoKarata > 0);

        return query.OrderBy(t => t.Cijena);
    }

    public async Task<IList<TipKarteDTO>> GetByDogadjajAsync(int dogadjajId)
    {
        var lista = await Context.TipoviKarata
            .Where(t => t.DogadjajId == dogadjajId)
            .OrderBy(t => t.Cijena)
            .ToListAsync();
        return Mapper.Map<List<TipKarteDTO>>(lista);
    }

    protected override async Task BeforeInsertAsync(TipoviKarataUpsertRequest request, TipoviKarata entity)
    {
        if (!await Context.Dogadjaji.AnyAsync(d => d.Id == request.DogadjajId))
            throw new UserException("Događaj ne postoji");
    }

    protected override async Task BeforeUpdateAsync(int id, TipoviKarataUpsertRequest request, TipoviKarata entity)
    {
        if (request.UkupnoKarata < entity.ProdanoKarata)
            throw new UserException($"Ne možete smanjiti ukupan broj karata ispod već prodanih ({entity.ProdanoKarata})");
        await Task.CompletedTask;
    }

    public override async Task<TipKarteDTO> DeleteAsync(int id)
    {
        var tip = await Context.TipoviKarata.FindAsync(id);
        if (tip == null) throw new UserException("Tip karte ne postoji");
        if (tip.ProdanoKarata > 0)
            throw new UserException("Ne možete obrisati tip karte sa već prodanim kartama");
        return await base.DeleteAsync(id);
    }
}
