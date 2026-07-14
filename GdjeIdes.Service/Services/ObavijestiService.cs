using GdjeIdes.Model.DTOs;
using GdjeIdes.Model.Exceptions;
using GdjeIdes.Model.Helpers;
using GdjeIdes.Model.Models;
using GdjeIdes.Model.Requests;
using GdjeIdes.Model.SearchObjects;
using GdjeIdes.Service.Database;
using GdjeIdes.Service.Interfaces;
using MapsterMapper;
using Microsoft.EntityFrameworkCore;

namespace GdjeIdes.Service.Services;

public class ObavijestiService : BaseService<ObavijestDTO, ObavijestiSearchObject, Obavijesti>, IObavijestiService
{
    private readonly IServiceProvider _serviceProvider;

    public ObavijestiService(GdjeIdesContext context, IMapper mapper, IServiceProvider serviceProvider)
        : base(context, mapper)
    {
        _serviceProvider = serviceProvider;
    }

    protected override IQueryable<Obavijesti> AddFilter(IQueryable<Obavijesti> query, ObavijestiSearchObject search)
    {
        if (search.PrimateljId.HasValue)
            query = query.Where(o => o.PrimateljId == search.PrimateljId.Value);

        if (!string.IsNullOrWhiteSpace(search.Tip))
            query = query.Where(o => o.Tip == search.Tip);

        if (search.IsRead.HasValue)
            query = query.Where(o => o.IsRead == search.IsRead.Value);

        return query.OrderByDescending(o => o.DatumKreiranja);
    }

    public async Task<PagedResult<ObavijestDTO>> GetForKorisnikAsync(int primateljId, ObavijestiSearchObject search)
    {
        search.PrimateljId = primateljId;
        return await GetAsync(search);
    }

    public async Task<ObavijestDTO> KreirajAsync(ObavijestInsertRequest request)
    {
        var obavijest = new Obavijesti
        {
            PrimateljId = request.PrimateljId,
            Tip = request.Tip,
            Naslov = request.Naslov,
            Poruka = request.Poruka,
            ActionUrl = request.ActionUrl,
            RelatedEntityId = request.RelatedEntityId,
            DatumKreiranja = DateTime.UtcNow,
            IsRead = false
        };
        Context.Obavijesti.Add(obavijest);
        await Context.SaveChangesAsync();

        var dto = Mapper.Map<ObavijestDTO>(obavijest);

        var publisher = _serviceProvider.GetService(typeof(INotificationPublisher)) as INotificationPublisher;
        if (publisher != null)
            await publisher.PushAsync(obavijest.PrimateljId, dto);

        return dto;
    }

    public async Task<ObavijestDTO> OznaciProcitanoAsync(int id)
    {
        var obavijest = await Context.Obavijesti.FindAsync(id)
            ?? throw new UserException("Obavijest nije pronađena");

        if (!obavijest.IsRead)
        {
            obavijest.IsRead = true;
            await Context.SaveChangesAsync();
        }
        return Mapper.Map<ObavijestDTO>(obavijest);
    }

    public async Task OznaciSveProcitanoAsync(int primateljId)
    {
        var neprocitane = await Context.Obavijesti
            .Where(o => o.PrimateljId == primateljId && !o.IsRead)
            .ToListAsync();
        foreach (var o in neprocitane)
            o.IsRead = true;
        if (neprocitane.Count > 0)
            await Context.SaveChangesAsync();
    }

    public async Task<int> BrojNeprocitanihAsync(int primateljId)
    {
        return await Context.Obavijesti.CountAsync(o => o.PrimateljId == primateljId && !o.IsRead);
    }
}
