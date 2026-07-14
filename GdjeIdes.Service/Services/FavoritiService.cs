using GdjeIdes.Model.DTOs;
using GdjeIdes.Model.Exceptions;
using GdjeIdes.Model.Models;
using GdjeIdes.Service.Database;
using GdjeIdes.Service.Interfaces;
using MapsterMapper;
using Microsoft.EntityFrameworkCore;

namespace GdjeIdes.Service.Services;

public class FavoritiService : IFavoritiService
{
    private readonly GdjeIdesContext _context;
    private readonly IMapper _mapper;

    public FavoritiService(GdjeIdesContext context, IMapper mapper)
    {
        _context = context;
        _mapper = mapper;
    }

    public async Task<bool> ToggleAsync(int korisnikId, int dogadjajId)
    {
        if (!await _context.Dogadjaji.AnyAsync(d => d.Id == dogadjajId))
            throw new UserException("Događaj ne postoji");

        var existing = await _context.Favoriti
            .FirstOrDefaultAsync(f => f.KorisnikId == korisnikId && f.DogadjajId == dogadjajId);

        if (existing != null)
        {
            _context.Favoriti.Remove(existing);
            await _context.SaveChangesAsync();
            return false;
        }

        _context.Favoriti.Add(new Favorit
        {
            KorisnikId = korisnikId,
            DogadjajId = dogadjajId,
            DatumDodavanja = DateTime.UtcNow
        });
        await _context.SaveChangesAsync();
        return true;
    }

    public async Task<IList<DogadjajDTO>> GetMojeAsync(int korisnikId)
    {
        var list = await _context.Favoriti
            .Where(f => f.KorisnikId == korisnikId)
            .OrderByDescending(f => f.DatumDodavanja)
            .Include(f => f.Dogadjaj).ThenInclude(d => d.Mjesto)
            .Include(f => f.Dogadjaj).ThenInclude(d => d.Organizator)
            .Select(f => f.Dogadjaj)
            .ToListAsync();

        var dtos = _mapper.Map<List<DogadjajDTO>>(list);
        foreach (var d in dtos) d.JeFavorit = true;
        return dtos;
    }

    public async Task<bool> IsFavoritAsync(int korisnikId, int dogadjajId)
    {
        return await _context.Favoriti
            .AnyAsync(f => f.KorisnikId == korisnikId && f.DogadjajId == dogadjajId);
    }
}
