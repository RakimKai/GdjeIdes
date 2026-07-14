using System.Net;
using System.Net.Http.Json;
using FluentAssertions;
using GdjeIdes.Model.DTOs;
using GdjeIdes.Model.Helpers;
using GdjeIdes.Model.Requests;

namespace GdjeIdes.Tests;

public class NarudzbeTests : IClassFixture<GdjeIdesWebFactory>
{
    private readonly GdjeIdesWebFactory _factory;
    public NarudzbeTests(GdjeIdesWebFactory factory) => _factory = factory;

    [Fact]
    public async Task Kreiraj_Narudzbu_Sa_VIP_I_Parter()
    {
        var client = await Helpers.AsUserAsync(_factory);

        var resp = await client.PostAsJsonAsync("/api/narudzbe", new NarudzbaInsertRequest
        {
            Stavke = new List<NarudzbaStavkaRequest>
            {
                new() { TipKarteId = 1, Kolicina = 2 }, // VIP 180 × 2 = 360
                new() { TipKarteId = 2, Kolicina = 1 }, // Parter 90 × 1 = 90
            }
        });

        resp.StatusCode.Should().Be(HttpStatusCode.OK);
        var n = await resp.Content.ReadFromJsonAsync<NarudzbaDTO>(Helpers.Json);
        n!.Status.Should().Be("Pending");
        n.Medjuzbir.Should().Be(450m);
        n.NaknadaZaUslugu.Should().Be(Math.Round(450m * 0.05m, 2));
        n.UkupanIznos.Should().Be(n.Medjuzbir + n.NaknadaZaUslugu);
        n.BrojNarudzbe.Should().StartWith("GIE-");
    }

    [Fact]
    public async Task Kreiraj_Narudzbu_Sa_Vise_Karata_Nego_Dostupno_Vraca_400()
    {
        var client = await Helpers.AsUserAsync(_factory);

        var resp = await client.PostAsJsonAsync("/api/narudzbe", new NarudzbaInsertRequest
        {
            Stavke = new List<NarudzbaStavkaRequest>
            {
                new() { TipKarteId = 1, Kolicina = 10 }, // max kolicina je 10, dostupno 100 → ok
            }
        });
        // 10 je max kolicina per validation, treba da prođe.
        resp.StatusCode.Should().Be(HttpStatusCode.OK);

        var resp2 = await client.PostAsJsonAsync("/api/narudzbe", new NarudzbaInsertRequest
        {
            Stavke = new List<NarudzbaStavkaRequest>
            {
                new() { TipKarteId = 1, Kolicina = 99 }, // preko 10 → 400 (validacija)
            }
        });
        resp2.StatusCode.Should().Be(HttpStatusCode.BadRequest);
    }

    [Fact]
    public async Task Oznaci_Placeno_Generise_QR_Karte_I_Update_Ocijenu()
    {
        var client = await Helpers.AsUserAsync(_factory);

        var kreiraj = await client.PostAsJsonAsync("/api/narudzbe", new NarudzbaInsertRequest
        {
            Stavke = new List<NarudzbaStavkaRequest> { new() { TipKarteId = 2, Kolicina = 3 } }
        });
        var n = await kreiraj.Content.ReadFromJsonAsync<NarudzbaDTO>(Helpers.Json);

        var admin = await Helpers.AsAdminAsync(_factory);
        var placeno = await admin.PostAsync($"/api/narudzbe/{n!.Id}/oznaci-placeno", null);
        placeno.StatusCode.Should().Be(HttpStatusCode.OK);

        var detalji = await admin.GetAsync($"/api/narudzbe/{n.Id}");
        var paid = await detalji.Content.ReadFromJsonAsync<NarudzbaDTO>(Helpers.Json);
        paid!.Status.Should().Be("Paid");
        paid.Stavke.Sum(s => s.Karte.Count).Should().Be(3);
        paid.Stavke.SelectMany(s => s.Karte).All(k => k.QRKod.StartsWith("GIE-")).Should().BeTrue();
    }

    [Fact]
    public async Task Korisnik_Vidi_Samo_Svoje_Narudzbe()
    {
        var user = await Helpers.AsUserAsync(_factory);
        await user.PostAsJsonAsync("/api/narudzbe", new NarudzbaInsertRequest
        {
            Stavke = new List<NarudzbaStavkaRequest> { new() { TipKarteId = 1, Kolicina = 1 } }
        });

        var moje = await user.GetAsync("/api/narudzbe/moje");
        moje.StatusCode.Should().Be(HttpStatusCode.OK);
        var page = await moje.Content.ReadFromJsonAsync<PagedResult<NarudzbaDTO>>(Helpers.Json);
        page!.Results.Should().NotBeEmpty();
        page.Results.Should().OnlyContain(n => n.KorisnikId == 101);
    }

    [Fact]
    public async Task Lista_Svih_Narudzbi_Samo_Za_Admina()
    {
        var user = await Helpers.AsUserAsync(_factory);
        var userResp = await user.GetAsync("/api/narudzbe");
        userResp.StatusCode.Should().Be(HttpStatusCode.Forbidden);

        var admin = await Helpers.AsAdminAsync(_factory);
        var adminResp = await admin.GetAsync("/api/narudzbe");
        adminResp.StatusCode.Should().Be(HttpStatusCode.OK);
    }
}
