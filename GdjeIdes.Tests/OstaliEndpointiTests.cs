using System.Net;
using System.Net.Http.Json;
using FluentAssertions;
using GdjeIdes.Model.DTOs;
using GdjeIdes.Model.DTOs.Reports;
using GdjeIdes.Model.Helpers;

namespace GdjeIdes.Tests;

public class OstaliEndpointiTests : IClassFixture<GdjeIdesWebFactory>
{
    private readonly GdjeIdesWebFactory _factory;
    public OstaliEndpointiTests(GdjeIdesWebFactory factory) => _factory = factory;

    [Fact]
    public async Task Kategorije_Anonimno()
    {
        var client = _factory.CreateClient();
        var resp = await client.GetAsync("/api/kategorije");
        resp.StatusCode.Should().Be(HttpStatusCode.OK);
        var page = await resp.Content.ReadFromJsonAsync<PagedResult<KategorijaDTO>>(Helpers.Json);
        page!.Count.Should().BeGreaterThan(0);
    }

    [Fact]
    public async Task Mjesta_Anonimno()
    {
        var client = _factory.CreateClient();
        var resp = await client.GetAsync("/api/mjesta");
        resp.StatusCode.Should().Be(HttpStatusCode.OK);
        var page = await resp.Content.ReadFromJsonAsync<PagedResult<MjestoDTO>>(Helpers.Json);
        page!.Results.Should().Contain(m => m.Naziv == "Zetra");
    }

    [Fact]
    public async Task TipoviKarata_Po_Dogadjaju()
    {
        var client = _factory.CreateClient();
        var resp = await client.GetAsync("/api/tipovikarata/po-dogadjaju/1");
        resp.StatusCode.Should().Be(HttpStatusCode.OK);
        var lista = await resp.Content.ReadFromJsonAsync<List<TipKarteDTO>>(Helpers.Json);
        lista!.Should().HaveCount(2);
        lista.Should().Contain(t => t.Naziv == "VIP");
        lista.Should().Contain(t => t.Naziv == "Parter");
    }

    [Fact]
    public async Task Recommender_Trending_Anonimno()
    {
        var client = _factory.CreateClient();
        var resp = await client.GetAsync("/api/recommender/trending?count=5");
        resp.StatusCode.Should().Be(HttpStatusCode.OK);
    }

    [Fact]
    public async Task Reports_Dashboard_Samo_Za_Admina()
    {
        var user = await Helpers.AsUserAsync(_factory);
        var userResp = await user.GetAsync("/api/reports/dashboard");
        userResp.StatusCode.Should().Be(HttpStatusCode.Forbidden);

        var admin = await Helpers.AsAdminAsync(_factory);
        var adminResp = await admin.GetAsync("/api/reports/dashboard");
        adminResp.StatusCode.Should().Be(HttpStatusCode.OK);
        var dash = await adminResp.Content.ReadFromJsonAsync<DashboardDTO>(Helpers.Json);
        dash!.UkupnoKorisnika.Should().BeGreaterThan(0);
        dash.UkupnoDogadjaja.Should().BeGreaterThan(0);
    }

    [Fact]
    public async Task Obavijesti_Bez_Tokena_401()
    {
        var client = _factory.CreateClient();
        var resp = await client.GetAsync("/api/obavijesti");
        resp.StatusCode.Should().Be(HttpStatusCode.Unauthorized);
    }

    [Fact]
    public async Task Korisnik_Pretplata_Na_Izvodjaca_Onda_Otpracen()
    {
        var user = await Helpers.AsUserAsync(_factory);
        var admin = await Helpers.AsAdminAsync(_factory);

        // Admin kreira izvođača
        var insert = await admin.PostAsJsonAsync("/api/izvodjaci", new
        {
            ime = "Test Izvođač",
            zanr = "Test",
        });
        insert.EnsureSuccessStatusCode();
        var iz = await insert.Content.ReadFromJsonAsync<IzvodjacDTO>(Helpers.Json);

        // User prati
        var prati = await user.PostAsync($"/api/izvodjaci/{iz!.Id}/prati", null);
        prati.StatusCode.Should().Be(HttpStatusCode.OK);

        var praceni = await user.GetAsync("/api/praceni-izvodjaci");
        praceni.StatusCode.Should().Be(HttpStatusCode.OK);
        var lista = await praceni.Content.ReadFromJsonAsync<List<PratiteljIzvodjacaDTO>>(Helpers.Json);
        lista!.Should().Contain(p => p.IzvodjacId == iz.Id);

        // User otprati
        var otprati = await user.DeleteAsync($"/api/izvodjaci/{iz.Id}/prati");
        otprati.StatusCode.Should().Be(HttpStatusCode.OK);
    }
}
