using System.Net;
using System.Net.Http.Json;
using FluentAssertions;
using GdjeIdes.Model.DTOs;
using GdjeIdes.Model.Helpers;
using GdjeIdes.Model.Requests;

namespace GdjeIdes.Tests;

public class DogadjajiTests : IClassFixture<GdjeIdesWebFactory>
{
    private readonly GdjeIdesWebFactory _factory;
    public DogadjajiTests(GdjeIdesWebFactory factory) => _factory = factory;

    [Fact]
    public async Task Get_Dogadjaji_Vraca_Listu_Anonimno()
    {
        var client = _factory.CreateClient();

        var resp = await client.GetAsync("/api/dogadjaji");

        resp.StatusCode.Should().Be(HttpStatusCode.OK);
        var page = await resp.Content.ReadFromJsonAsync<PagedResult<DogadjajDTO>>(Helpers.Json);
        page!.Count.Should().BeGreaterThan(0);
        page.Results.Should().Contain(d => d.Naziv.Contains("Dino Merlin"));
    }

    [Fact]
    public async Task GetById_Vraca_Dogadjaj_Sa_Mjestom_I_Organizatorom()
    {
        var client = _factory.CreateClient();

        var resp = await client.GetAsync("/api/dogadjaji/1");

        resp.StatusCode.Should().Be(HttpStatusCode.OK);
        var dto = await resp.Content.ReadFromJsonAsync<DogadjajDTO>(Helpers.Json);
        dto!.Id.Should().Be(1);
        dto.MjestoId.Should().Be(1);
        dto.OrganizatorId.Should().Be(1);
    }

    [Fact]
    public async Task Insert_Bez_Admin_Tokena_Vraca_401_Ili_403()
    {
        var client = _factory.CreateClient();

        var resp = await client.PostAsJsonAsync("/api/dogadjaji", new DogadjajiInsertRequest
        {
            Naziv = "Test događaj",
            Datum = DateTime.UtcNow.AddDays(10),
            Vrijeme = new TimeSpan(20, 0, 0),
            MjestoId = 1, OrganizatorId = 1,
            Status = "Aktivan",
        });

        resp.StatusCode.Should().BeOneOf(HttpStatusCode.Unauthorized, HttpStatusCode.Forbidden);
    }

    [Fact]
    public async Task Admin_Moze_Kreirati_Dogadjaj()
    {
        var client = await Helpers.AsAdminAsync(_factory);

        var resp = await client.PostAsJsonAsync("/api/dogadjaji", new DogadjajiInsertRequest
        {
            Naziv = "Hamlet — Test",
            Datum = DateTime.UtcNow.AddDays(15),
            Vrijeme = new TimeSpan(19, 30, 0),
            MjestoId = 1, OrganizatorId = 1,
            Status = "Aktivan",
        });

        resp.StatusCode.Should().Be(HttpStatusCode.OK);
        var dto = await resp.Content.ReadFromJsonAsync<DogadjajDTO>(Helpers.Json);
        dto!.Naziv.Should().Be("Hamlet — Test");
        dto.Id.Should().BeGreaterThan(0);
    }

    [Fact]
    public async Task Korisnik_Ne_Moze_Kreirati_Dogadjaj()
    {
        var client = await Helpers.AsUserAsync(_factory);

        var resp = await client.PostAsJsonAsync("/api/dogadjaji", new DogadjajiInsertRequest
        {
            Naziv = "Pokušaj",
            Datum = DateTime.UtcNow.AddDays(10),
            Vrijeme = new TimeSpan(20, 0, 0),
            MjestoId = 1, OrganizatorId = 1,
            Status = "Aktivan",
        });

        resp.StatusCode.Should().Be(HttpStatusCode.Forbidden);
    }
}
