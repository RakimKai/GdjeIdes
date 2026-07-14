using GdjeIdes.Model.DTOs;
using GdjeIdes.Model.Models;
using GdjeIdes.Model.Requests;
using GdjeIdes.Model.SearchObjects;
using GdjeIdes.Service.Database;
using GdjeIdes.Service.Interfaces;
using MapsterMapper;
using Microsoft.EntityFrameworkCore;

namespace GdjeIdes.Service.Services;

public class MjestaService : BaseCRUDService<MjestoDTO, MjestaSearchObject, Mjesta, MjestaUpsertRequest, MjestaUpsertRequest>, IMjestaService
{
    public MjestaService(GdjeIdesContext context, IMapper mapper) : base(context, mapper)
    {
    }

    protected override IQueryable<Mjesta> AddFilter(IQueryable<Mjesta> query, MjestaSearchObject search)
    {
        if (!string.IsNullOrWhiteSpace(search.Naziv))
            query = query.Where(m => m.Naziv.Contains(search.Naziv));

        if (!string.IsNullOrWhiteSpace(search.Grad))
            query = query.Where(m => m.Grad.Contains(search.Grad));

        if (search.KapacitetOd.HasValue)
            query = query.Where(m => m.Kapacitet >= search.KapacitetOd.Value);

        if (search.KapacitetDo.HasValue)
            query = query.Where(m => m.Kapacitet <= search.KapacitetDo.Value);

        if (search.ImaParking.HasValue)
            query = query.Where(m => m.ImaParking == search.ImaParking.Value);

        if (search.ImaPristupZaInvalide.HasValue)
            query = query.Where(m => m.ImaPristupZaInvalide == search.ImaPristupZaInvalide.Value);

        return query;
    }

    public override async Task<GdjeIdes.Model.Helpers.PagedResult<MjestoDTO>> GetAsync(MjestaSearchObject search)
    {
        var result = await base.GetAsync(search);
        if (result.Results != null && result.Results.Count > 0)
        {
            var now = DateTime.Now;
            var ids = result.Results.Select(r => r.Id).ToList();
            var counts = await Context.Dogadjaji
                .Where(d => ids.Contains(d.MjestoId) && d.Datum > now)
                .GroupBy(d => d.MjestoId)
                .Select(g => new { Id = g.Key, Count = g.Count() })
                .ToDictionaryAsync(x => x.Id, x => x.Count);
            foreach (var r in result.Results)
                r.BrojPredstojecihDogadjaja = counts.TryGetValue(r.Id, out var c) ? c : 0;
        }
        return result;
    }

    public override async Task<MjestoDTO> GetByIdAsync(int id)
    {
        var dto = await base.GetByIdAsync(id);
        var now = DateTime.Now;
        dto.BrojPredstojecihDogadjaja = await Context.Dogadjaji.CountAsync(d => d.MjestoId == id && d.Datum > now);
        return dto;
    }
}
