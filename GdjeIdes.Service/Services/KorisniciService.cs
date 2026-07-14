using System.Security.Cryptography;
using System.Text;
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

public class KorisniciService : BaseCRUDService<KorisnikDTO, KorisniciSearchObject, Korisnici, KorisniciInsertRequest, KorisniciUpdateRequest>, IKorisniciService
{
    public KorisniciService(GdjeIdesContext context, IMapper mapper) : base(context, mapper)
    {
    }

    protected override IQueryable<Korisnici> AddFilter(IQueryable<Korisnici> query, KorisniciSearchObject search)
    {
        if (!string.IsNullOrWhiteSpace(search.Ime))
            query = query.Where(k => k.Ime.Contains(search.Ime));

        if (!string.IsNullOrWhiteSpace(search.Prezime))
            query = query.Where(k => k.Prezime.Contains(search.Prezime));

        if (!string.IsNullOrWhiteSpace(search.Email))
            query = query.Where(k => k.Email.Contains(search.Email));

        if (!string.IsNullOrWhiteSpace(search.KorisnickoIme))
            query = query.Where(k => k.KorisnickoIme.Contains(search.KorisnickoIme));

        if (search.IsPremium.HasValue)
            query = query.Where(k => k.IsPremium == search.IsPremium.Value);

        if (!string.IsNullOrWhiteSpace(search.Lokacija))
            query = query.Where(k => k.Lokacija != null && k.Lokacija.Contains(search.Lokacija));

        return query;
    }

    protected override IQueryable<Korisnici> AddInclude(IQueryable<Korisnici> query, KorisniciSearchObject search)
    {
        if (search.IncludeUloge)
            query = query.Include(k => k.KorisniciUloge).ThenInclude(ku => ku.Uloga);

        return query;
    }

    public override async Task<GdjeIdes.Model.Helpers.PagedResult<KorisnikDTO>> GetAsync(KorisniciSearchObject search)
    {
        var result = await base.GetAsync(search);
        if (result.Results != null && result.Results.Count > 0)
        {
            var ids = result.Results.Select(r => r.Id).ToList();
            var counts = await Context.Narudzbe
                .Where(n => ids.Contains(n.KorisnikId) && n.Status == "Paid")
                .GroupBy(n => n.KorisnikId)
                .Select(g => new { Id = g.Key, Count = g.Count() })
                .ToDictionaryAsync(x => x.Id, x => x.Count);
            foreach (var r in result.Results)
            {
                r.BrojKupovina = counts.TryGetValue(r.Id, out var c) ? c : 0;
            }
        }
        return result;
    }

    public override async Task<KorisnikDTO> GetByIdAsync(int id)
    {
        var dto = await base.GetByIdAsync(id);
        dto.BrojKupovina = await Context.Narudzbe.CountAsync(n => n.KorisnikId == id && n.Status == "Paid");
        return dto;
    }

    public async Task<KorisnikDTO> LoginAsync(LoginRequest request)
    {
        var korisnik = await Context.Korisnici
            .Include(k => k.KorisniciUloge)
            .ThenInclude(ku => ku.Uloga)
            .IgnoreQueryFilters()
            .FirstOrDefaultAsync(k => k.KorisnickoIme == request.KorisnickoIme);

        if (korisnik == null)
            throw new UserException("Pogrešno korisničko ime ili lozinka");

        if (korisnik.IsDeleted)
            throw new UserException("Ovaj korisnički račun je obrisan");

        var hash = GenerateHash(korisnik.LozinkaSalt, request.Lozinka);

        if (hash != korisnik.LozinkaHash)
            throw new UserException("Pogrešno korisničko ime ili lozinka");

        var dto = Mapper.Map<KorisnikDTO>(korisnik);
        dto.Uloge = korisnik.KorisniciUloge.Select(ku => ku.Uloga.Naziv).ToList();

        return dto;
    }

    public async Task<KorisnikDTO> RegisterAsync(KorisniciInsertRequest request)
    {
        // Check if email already exists
        if (await Context.Korisnici.IgnoreQueryFilters().AnyAsync(k => k.Email == request.Email))
            throw new UserException("Korisnik sa ovom email adresom već postoji");

        // Check if username already exists
        if (await Context.Korisnici.IgnoreQueryFilters().AnyAsync(k => k.KorisnickoIme == request.KorisnickoIme))
            throw new UserException("Korisničko ime je zauzeto");

        var korisnik = Mapper.Map<Korisnici>(request);

        korisnik.LozinkaSalt = GenerateSalt();
        korisnik.LozinkaHash = GenerateHash(korisnik.LozinkaSalt, request.Lozinka);
        korisnik.DatumRegistracije = DateTime.Now;

        await Context.Korisnici.AddAsync(korisnik);
        await Context.SaveChangesAsync();

        // Assign default role "Korisnik"
        var korisnikUloga = new KorisniciUloge
        {
            KorisnikId = korisnik.Id,
            UlogaId = 2, // Korisnik role
            DatumDodjele = DateTime.Now
        };

        await Context.KorisniciUloge.AddAsync(korisnikUloga);
        await Context.SaveChangesAsync();

        var dto = Mapper.Map<KorisnikDTO>(korisnik);
        dto.Uloge = new List<string> { "Korisnik" };

        return dto;
    }

    public async Task<KorisnikDTO> PromijeniLozinkuAsync(int id, PromjenaLozinkeRequest request)
    {
        var korisnik = await Context.Korisnici.FindAsync(id);

        if (korisnik == null)
            throw new UserException("Korisnik nije pronađen");

        var staraHash = GenerateHash(korisnik.LozinkaSalt, request.StaraLozinka);

        if (staraHash != korisnik.LozinkaHash)
            throw new UserException("Stara lozinka nije ispravna");

        korisnik.LozinkaSalt = GenerateSalt();
        korisnik.LozinkaHash = GenerateHash(korisnik.LozinkaSalt, request.NovaLozinka);

        await Context.SaveChangesAsync();

        return Mapper.Map<KorisnikDTO>(korisnik);
    }

    public async Task<KorisnikDTO> GetProfilAsync(int id)
    {
        var korisnik = await Context.Korisnici
            .Include(k => k.KorisniciUloge)
            .ThenInclude(ku => ku.Uloga)
            .FirstOrDefaultAsync(k => k.Id == id);

        if (korisnik == null)
            throw new UserException("Korisnik nije pronađen");

        var dto = Mapper.Map<KorisnikDTO>(korisnik);
        dto.Uloge = korisnik.KorisniciUloge.Select(ku => ku.Uloga.Naziv).ToList();

        return dto;
    }

    public override async Task<KorisnikDTO> DeleteAsync(int id)
    {
        var korisnik = await Context.Korisnici.FindAsync(id);

        if (korisnik == null)
            throw new UserException("Korisnik nije pronađen");

        // Soft delete
        korisnik.IsDeleted = true;
        await Context.SaveChangesAsync();

        return Mapper.Map<KorisnikDTO>(korisnik);
    }

    public async Task<KorisnikDTO> AktivirajAsync(int id)
    {
        var korisnik = await Context.Korisnici.IgnoreQueryFilters().FirstOrDefaultAsync(k => k.Id == id);
        if (korisnik == null) throw new UserException("Korisnik nije pronađen");
        korisnik.IsDeleted = false;
        await Context.SaveChangesAsync();
        return Mapper.Map<KorisnikDTO>(korisnik);
    }

    protected override async Task BeforeInsertAsync(KorisniciInsertRequest request, Korisnici entity)
    {
        if (await Context.Korisnici.IgnoreQueryFilters().AnyAsync(k => k.Email == request.Email))
            throw new UserException("Korisnik sa ovom email adresom već postoji");

        if (await Context.Korisnici.IgnoreQueryFilters().AnyAsync(k => k.KorisnickoIme == request.KorisnickoIme))
            throw new UserException("Korisničko ime je zauzeto");

        entity.LozinkaSalt = GenerateSalt();
        entity.LozinkaHash = GenerateHash(entity.LozinkaSalt, request.Lozinka);
        entity.DatumRegistracije = DateTime.Now;
    }

    private static string GenerateSalt()
    {
        var buffer = new byte[16];
        using var rng = RandomNumberGenerator.Create();
        rng.GetBytes(buffer);
        return Convert.ToBase64String(buffer);
    }

    private static string GenerateHash(string salt, string password)
    {
        var src = Convert.FromBase64String(salt);
        var bytes = Encoding.UTF8.GetBytes(password);
        var dst = new byte[src.Length + bytes.Length];

        Buffer.BlockCopy(src, 0, dst, 0, src.Length);
        Buffer.BlockCopy(bytes, 0, dst, src.Length, bytes.Length);

        using var sha256 = SHA256.Create();
        var hash = sha256.ComputeHash(dst);
        return Convert.ToBase64String(hash);
    }
}
