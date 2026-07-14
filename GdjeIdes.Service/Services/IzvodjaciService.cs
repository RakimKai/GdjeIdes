using GdjeIdes.Model.DTOs;
using GdjeIdes.Model.Models;
using GdjeIdes.Model.Requests;
using GdjeIdes.Model.SearchObjects;
using GdjeIdes.Service.Database;
using GdjeIdes.Service.Interfaces;
using MapsterMapper;
using Microsoft.EntityFrameworkCore;

namespace GdjeIdes.Service.Services;

public class IzvodjaciService : BaseCRUDService<IzvodjacDTO, IzvodjaciSearchObject, Izvodjaci, IzvodjaciUpsertRequest, IzvodjaciUpsertRequest>, IIzvodjaciService
{
    public IzvodjaciService(GdjeIdesContext context, IMapper mapper) : base(context, mapper)
    {
    }

    protected override IQueryable<Izvodjaci> AddFilter(IQueryable<Izvodjaci> query, IzvodjaciSearchObject search)
    {
        if (!string.IsNullOrWhiteSpace(search.Ime))
            query = query.Where(i => i.Ime.Contains(search.Ime));

        if (!string.IsNullOrWhiteSpace(search.Zanr))
            query = query.Where(i => i.Zanr != null && i.Zanr.Contains(search.Zanr));

        // Ordering
        query = search.OrderBy switch
        {
            "Ime" => search.OrderDescending ? query.OrderByDescending(i => i.Ime) : query.OrderBy(i => i.Ime),
            "BrojPratitelja" => search.OrderDescending ? query.OrderByDescending(i => i.BrojPratitelja) : query.OrderBy(i => i.BrojPratitelja),
            "Ocjena" => search.OrderDescending ? query.OrderByDescending(i => i.ProsjecnaOcjena) : query.OrderBy(i => i.ProsjecnaOcjena),
            _ => query.OrderBy(i => i.Ime)
        };

        return query;
    }

    public override async Task<GdjeIdes.Model.Helpers.PagedResult<IzvodjacDTO>> GetAsync(IzvodjaciSearchObject search)
    {
        var result = await base.GetAsync(search);
        if (result.Results != null && result.Results.Count > 0)
        {
            var now = DateTime.Now;
            var ids = result.Results.Select(r => r.Id).ToList();
            var counts = await Context.DogadjajiIzvodjaci
                .Where(di => ids.Contains(di.IzvodjacId) && di.Dogadjaj.Datum > now)
                .GroupBy(di => di.IzvodjacId)
                .Select(g => new { Id = g.Key, Count = g.Count() })
                .ToDictionaryAsync(x => x.Id, x => x.Count);
            foreach (var r in result.Results)
                r.BrojPredstojecihDogadjaja = counts.TryGetValue(r.Id, out var c) ? c : 0;
        }
        return result;
    }

    public override async Task<IzvodjacDTO> GetByIdAsync(int id)
    {
        var dto = await base.GetByIdAsync(id);
        var now = DateTime.Now;
        dto.BrojPredstojecihDogadjaja = await Context.DogadjajiIzvodjaci.CountAsync(di => di.IzvodjacId == id && di.Dogadjaj.Datum > now);
        return dto;
    }

    public async Task<IList<IzvodjacDTO>> GetTrendingAsync(int count = 10)
    {
        var izvodjaci = await Context.Izvodjaci
            .OrderByDescending(i => i.BrojPratitelja)
            .Take(count)
            .ToListAsync();

        return Mapper.Map<List<IzvodjacDTO>>(izvodjaci);
    }
}
