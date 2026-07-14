using System.Security.Cryptography;
using System.Text;
using GdjeIdes.Model.Models;
using GdjeIdes.Service.Database;
using GdjeIdes.Service.Interfaces;
using Microsoft.AspNetCore.Hosting;
using Microsoft.AspNetCore.Mvc.Testing;
using Microsoft.AspNetCore.TestHost;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Configuration;
using Microsoft.Extensions.DependencyInjection;
using Microsoft.Extensions.DependencyInjection.Extensions;
using Microsoft.Extensions.Hosting;

namespace GdjeIdes.Tests;

public class GdjeIdesWebFactory : WebApplicationFactory<Program>
{
    public string DbName { get; } = $"GdjeIdesTests-{Guid.NewGuid()}";

    static GdjeIdesWebFactory()
    {
        // Env vars su čitljive odmah u Program.cs preko `builder.Configuration`.
        Environment.SetEnvironmentVariable("ASPNETCORE_ENVIRONMENT", "Test");
        Environment.SetEnvironmentVariable("Jwt__Key", "TestKljucZaJwtKojiMoraBitiBaremTridesetDvaKaraktera1234567890");
        Environment.SetEnvironmentVariable("Jwt__Issuer", "GdjeIdes.API");
        Environment.SetEnvironmentVariable("Jwt__Audience", "GdjeIdes.Clients");
        Environment.SetEnvironmentVariable("Jwt__ExpirationMinutes", "60");
        Environment.SetEnvironmentVariable("ConnectionStrings__GdjeIdes", "");
    }

    protected override void ConfigureWebHost(IWebHostBuilder builder)
    {
        builder.UseEnvironment("Test");

        builder.ConfigureTestServices(services =>
        {
            // Zamijeni SQL Server DbContext s InMemory
            services.RemoveAll<DbContextOptions<GdjeIdesContext>>();
            services.RemoveAll<DbContextOptions>();
            services.RemoveAll<GdjeIdesContext>();

            services.AddDbContext<GdjeIdesContext>(opts =>
            {
                opts.UseInMemoryDatabase(DbName);
                opts.ConfigureWarnings(w => w.Ignore(Microsoft.EntityFrameworkCore.Diagnostics.InMemoryEventId.TransactionIgnoredWarning));
            });

            services.RemoveAll<IEmailPublisher>();
            services.AddSingleton<IEmailPublisher, NoopEmailPublisher>();

        });
    }

    protected override IHost CreateHost(IHostBuilder builder)
    {
        var host = base.CreateHost(builder);
        using var scope = host.Services.CreateScope();
        var db = scope.ServiceProvider.GetRequiredService<GdjeIdesContext>();
        Seed(db);
        return host;
    }

    private static void Seed(GdjeIdesContext db)
    {
        db.Database.EnsureCreated();

        // Korisnici/Uloge/Kategorije već seedani preko OnModelCreating (HasData) — preskoči.
        if (db.Dogadjaji.Any()) return;

        var (saltA, hashA) = HashPassword("admin123");
        if (!db.Korisnici.Any(k => k.KorisnickoIme == "admintest"))
        {
            db.Korisnici.Add(new Korisnici
            {
                Id = 100, Ime = "Admin", Prezime = "Test",
                Email = "admin@test.ba", KorisnickoIme = "admintest",
                LozinkaSalt = saltA, LozinkaHash = hashA,
                DatumRegistracije = DateTime.UtcNow, IsDeleted = false,
                IsPremium = true, Lokacija = "Sarajevo",
            });
            db.KorisniciUloge.Add(new KorisniciUloge { KorisnikId = 100, UlogaId = 1, DatumDodjele = DateTime.UtcNow });
        }
        var (saltU, hashU) = HashPassword("user123");
        if (!db.Korisnici.Any(k => k.KorisnickoIme == "mobiletest"))
        {
            db.Korisnici.Add(new Korisnici
            {
                Id = 101, Ime = "Mobile", Prezime = "User",
                Email = "user@test.ba", KorisnickoIme = "mobiletest",
                LozinkaSalt = saltU, LozinkaHash = hashU,
                DatumRegistracije = DateTime.UtcNow, IsDeleted = false,
                IsPremium = false, Lokacija = "Mostar",
            });
            db.KorisniciUloge.Add(new KorisniciUloge { KorisnikId = 101, UlogaId = 2, DatumDodjele = DateTime.UtcNow });
        }

        var mjesto = new Mjesta { Id = 1, Naziv = "Zetra", Adresa = "Alipašina bb", Grad = "Sarajevo", Kapacitet = 12000 };
        var organizator = new Organizatori { Id = 1, Naziv = "Sarajevo Event", Grad = "Sarajevo", IsVerifikovan = true };
        db.Mjesta.Add(mjesto);
        db.Organizatori.Add(organizator);

        var dogadjaj = new Dogadjaji
        {
            Id = 1, Naziv = "Dino Merlin — Veliki Koncert",
            KratakOpis = "Najveći koncert godine",
            Datum = DateTime.UtcNow.AddDays(30), Vrijeme = new TimeSpan(20, 0, 0),
            MjestoId = 1, OrganizatorId = 1, Status = "Aktivan",
            MinCijena = 45m, MaxCijena = 180m,
            DatumKreiranja = DateTime.UtcNow,
        };
        db.Dogadjaji.Add(dogadjaj);

        var tipVip = new TipoviKarata { Id = 1, DogadjajId = 1, Naziv = "VIP", Cijena = 180m, UkupnoKarata = 100, ProdanoKarata = 0 };
        var tipParter = new TipoviKarata { Id = 2, DogadjajId = 1, Naziv = "Parter", Cijena = 90m, UkupnoKarata = 500, ProdanoKarata = 0 };
        db.TipoviKarata.AddRange(tipVip, tipParter);

        db.SaveChanges();
    }

    private static (string Salt, string Hash) HashPassword(string password)
    {
        var saltBytes = new byte[16];
        using var rng = RandomNumberGenerator.Create();
        rng.GetBytes(saltBytes);
        var salt = Convert.ToBase64String(saltBytes);

        var src = Convert.FromBase64String(salt);
        var pwd = Encoding.UTF8.GetBytes(password);
        var dst = new byte[src.Length + pwd.Length];
        Buffer.BlockCopy(src, 0, dst, 0, src.Length);
        Buffer.BlockCopy(pwd, 0, dst, src.Length, pwd.Length);
        using var sha = SHA256.Create();
        var hash = Convert.ToBase64String(sha.ComputeHash(dst));
        return (salt, hash);
    }
}

public class NoopEmailPublisher : IEmailPublisher
{
    public Task PublishAsync(GdjeIdes.Model.Messages.EmailMessage message) => Task.CompletedTask;
}
