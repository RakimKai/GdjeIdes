using System.Net;
using System.Net.Http.Json;
using FluentAssertions;
using GdjeIdes.Model.DTOs;
using GdjeIdes.Model.Requests;

namespace GdjeIdes.Tests;

public class AuthTests : IClassFixture<GdjeIdesWebFactory>
{
    private readonly GdjeIdesWebFactory _factory;
    public AuthTests(GdjeIdesWebFactory factory) => _factory = factory;

    [Fact]
    public async Task Login_S_Ispravnim_Kredencijalima_Vraca_Token()
    {
        var client = _factory.CreateClient();

        var resp = await client.PostAsJsonAsync("/api/auth/login",
            new LoginRequest { KorisnickoIme = "admintest", Lozinka = "admin123" });

        resp.StatusCode.Should().Be(HttpStatusCode.OK);
        var body = await resp.Content.ReadFromJsonAsync<LoginResponseDTO>(Helpers.Json);

        body.Should().NotBeNull();
        body!.Token.Should().NotBeNullOrEmpty();
        body.User.KorisnickoIme.Should().Be("admintest");
        body.User.Uloge.Should().Contain("Administrator");
        body.ExpiresAt.Should().BeAfter(DateTime.UtcNow);
    }

    [Fact]
    public async Task Login_S_Pogresnom_Lozinkom_Vraca_400()
    {
        var client = _factory.CreateClient();

        var resp = await client.PostAsJsonAsync("/api/auth/login",
            new LoginRequest { KorisnickoIme = "admintest", Lozinka = "pogresno" });

        resp.StatusCode.Should().Be(HttpStatusCode.BadRequest);
    }

    [Fact]
    public async Task Login_S_Nepostojecim_Korisnikom_Vraca_400()
    {
        var client = _factory.CreateClient();

        var resp = await client.PostAsJsonAsync("/api/auth/login",
            new LoginRequest { KorisnickoIme = "nepostoji", Lozinka = "test" });

        resp.StatusCode.Should().Be(HttpStatusCode.BadRequest);
    }

    [Fact]
    public async Task Register_Kreira_Novog_Korisnika_S_Default_Ulogom_Korisnik()
    {
        var client = _factory.CreateClient();
        var unique = Guid.NewGuid().ToString("N").Substring(0, 8);

        var resp = await client.PostAsJsonAsync("/api/auth/register",
            new KorisniciInsertRequest
            {
                Ime = "Novi", Prezime = "Korisnik",
                Email = $"novi-{unique}@test.ba",
                KorisnickoIme = $"novi{unique}",
                Lozinka = "lozinka123",
                LozinkaPotvrda = "lozinka123",
                Telefon = "061123456",
                Lokacija = "Tuzla",
            });

        resp.StatusCode.Should().Be(HttpStatusCode.OK);
        var body = await resp.Content.ReadFromJsonAsync<LoginResponseDTO>(Helpers.Json);

        body.Should().NotBeNull();
        body!.Token.Should().NotBeNullOrEmpty();
        body.User.Ime.Should().Be("Novi");
        body.User.Uloge.Should().Contain("Korisnik");
        body.User.Uloge.Should().NotContain("Administrator");
    }

    [Fact]
    public async Task Register_Sa_Postojecim_Emailom_Vraca_400()
    {
        var client = _factory.CreateClient();

        var resp = await client.PostAsJsonAsync("/api/auth/register",
            new KorisniciInsertRequest
            {
                Ime = "Test", Prezime = "Duplikat",
                Email = "admin@test.ba", // već postoji u seed-u
                KorisnickoIme = "novi-username-" + Guid.NewGuid().ToString("N")[..6],
                Lozinka = "lozinka123",
                LozinkaPotvrda = "lozinka123",
            });

        resp.StatusCode.Should().Be(HttpStatusCode.BadRequest);
    }

    [Fact]
    public async Task Register_Sa_Postojecim_Username_Vraca_400()
    {
        var client = _factory.CreateClient();

        var resp = await client.PostAsJsonAsync("/api/auth/register",
            new KorisniciInsertRequest
            {
                Ime = "Test", Prezime = "Duplikat",
                Email = $"novi-{Guid.NewGuid():N}@test.ba",
                KorisnickoIme = "admintest", // već postoji
                Lozinka = "lozinka123",
                LozinkaPotvrda = "lozinka123",
            });

        resp.StatusCode.Should().Be(HttpStatusCode.BadRequest);
    }

    [Fact]
    public async Task Zasticena_Ruta_Bez_Tokena_Vraca_401()
    {
        var client = _factory.CreateClient();

        var resp = await client.GetAsync("/api/korisnici/101");

        resp.StatusCode.Should().Be(HttpStatusCode.Unauthorized);
    }

    [Fact]
    public async Task Zasticena_Ruta_S_Tokenom_Vraca_200()
    {
        var client = await Helpers.AsAdminAsync(_factory);

        var resp = await client.GetAsync("/api/korisnici/101");

        resp.StatusCode.Should().Be(HttpStatusCode.OK);
        var dto = await resp.Content.ReadFromJsonAsync<KorisnikDTO>(Helpers.Json);
        dto!.KorisnickoIme.Should().Be("mobiletest");
    }
}
