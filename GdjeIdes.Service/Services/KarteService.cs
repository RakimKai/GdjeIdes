using GdjeIdes.Model.DTOs;
using GdjeIdes.Model.Exceptions;
using GdjeIdes.Model.Helpers;
using GdjeIdes.Model.Models;
using GdjeIdes.Model.SearchObjects;
using GdjeIdes.Service.Database;
using GdjeIdes.Service.Interfaces;
using MapsterMapper;
using Microsoft.EntityFrameworkCore;

namespace GdjeIdes.Service.Services;

public class KarteService : BaseService<KartaDTO, KarteSearchObject, Karte>, IKarteService
{
    public KarteService(GdjeIdesContext context, IMapper mapper) : base(context, mapper) { }

    protected override IQueryable<Karte> AddFilter(IQueryable<Karte> query, KarteSearchObject search)
    {
        if (!string.IsNullOrWhiteSpace(search.QRKod))
            query = query.Where(k => k.QRKod == search.QRKod);

        if (search.IsKoristena.HasValue)
            query = query.Where(k => k.IsKoristena == search.IsKoristena.Value);

        if (search.NarudzbaId.HasValue)
            query = query.Where(k => k.NarudzbaStavka.NarudzbaId == search.NarudzbaId.Value);

        if (search.KorisnikId.HasValue)
            query = query.Where(k => k.NarudzbaStavka.Narudzba.KorisnikId == search.KorisnikId.Value);

        if (search.DogadjajId.HasValue)
            query = query.Where(k => k.NarudzbaStavka.TipKarte.DogadjajId == search.DogadjajId.Value);

        return query.OrderByDescending(k => k.Id);
    }

    protected override IQueryable<Karte> AddInclude(IQueryable<Karte> query, KarteSearchObject search)
    {
        if (search.IncludeDetalji)
        {
            query = query
                .Include(k => k.NarudzbaStavka).ThenInclude(s => s.Narudzba).ThenInclude(n => n.Korisnik)
                .Include(k => k.NarudzbaStavka).ThenInclude(s => s.TipKarte).ThenInclude(t => t.Dogadjaj).ThenInclude(d => d.Mjesto);
        }
        return query;
    }

    public async Task<PagedResult<KartaDTO>> GetByKorisnikAsync(int korisnikId, KarteSearchObject search)
    {
        search.KorisnikId = korisnikId;
        search.IncludeDetalji = true;
        return await GetAsync(search);
    }

    public async Task<KartaValidationDTO> ValidirajAsync(string qrKod)
    {
        var karta = await LoadKarta(qrKod);
        return BuildValidationResult(karta, validatingForUse: false);
    }

    public async Task<KartaValidationDTO> OznaciKoristenuAsync(string qrKod)
    {
        var karta = await LoadKarta(qrKod);

        if (karta == null)
            return new KartaValidationDTO { IsValjana = false, Poruka = "Karta sa ovim QR kodom ne postoji" };

        if (karta.IsKoristena)
            return BuildValidationResult(karta, validatingForUse: true);

        var narudzba = karta.NarudzbaStavka.Narudzba;
        if (narudzba.Status != "Paid")
            return new KartaValidationDTO { IsValjana = false, Poruka = $"Karta nije validna - narudžba je u statusu '{narudzba.Status}'" };

        karta.IsKoristena = true;
        karta.DatumKoristenja = DateTime.UtcNow;
        await Context.SaveChangesAsync();

        var dto = BuildValidationResult(karta, validatingForUse: false);
        dto.Poruka = "Karta je uspješno označena kao iskorištena";
        return dto;
    }

    private async Task<Karte?> LoadKarta(string qrKod)
    {
        return await Context.Karte
            .Include(k => k.NarudzbaStavka).ThenInclude(s => s.Narudzba).ThenInclude(n => n.Korisnik)
            .Include(k => k.NarudzbaStavka).ThenInclude(s => s.TipKarte).ThenInclude(t => t.Dogadjaj).ThenInclude(d => d.Mjesto)
            .FirstOrDefaultAsync(k => k.QRKod == qrKod);
    }

    private KartaValidationDTO BuildValidationResult(Karte? karta, bool validatingForUse)
    {
        if (karta == null)
            return new KartaValidationDTO { IsValjana = false, Poruka = "Karta sa ovim QR kodom ne postoji" };

        var narudzba = karta.NarudzbaStavka.Narudzba;
        var tip = karta.NarudzbaStavka.TipKarte;
        var dogadjaj = tip.Dogadjaj;

        var dto = new KartaValidationDTO
        {
            Karta = Mapper.Map<KartaDTO>(karta),
            NazivDogadjaja = dogadjaj.Naziv,
            DatumDogadjaja = dogadjaj.Datum,
            NazivMjesta = dogadjaj.Mjesto?.Naziv,
            TipKarte = tip.Naziv,
            VlasnikIme = $"{narudzba.Korisnik.Ime} {narudzba.Korisnik.Prezime}"
        };

        if (narudzba.Status != "Paid")
        {
            dto.IsValjana = false;
            dto.Poruka = $"Narudžba je u statusu '{narudzba.Status}'";
        }
        else if (karta.IsKoristena)
        {
            dto.IsValjana = false;
            dto.Poruka = validatingForUse
                ? $"Karta je već iskorištena ({karta.DatumKoristenja:dd.MM.yyyy HH:mm})"
                : $"Karta je već iskorištena ({karta.DatumKoristenja:dd.MM.yyyy HH:mm})";
        }
        else
        {
            dto.IsValjana = true;
            dto.Poruka = "Karta je validna";
        }

        return dto;
    }
}
