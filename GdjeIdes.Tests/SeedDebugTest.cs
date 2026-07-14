using FluentAssertions;
using GdjeIdes.Service.Database;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.DependencyInjection;

namespace GdjeIdes.Tests;

public class SeedDebugTest : IClassFixture<GdjeIdesWebFactory>
{
    private readonly GdjeIdesWebFactory _factory;
    public SeedDebugTest(GdjeIdesWebFactory factory) => _factory = factory;

    [Fact]
    public void Seed_Postoji_U_DB()
    {
        // forsiraj kreiranje hosta
        _ = _factory.CreateClient();

        using var scope = _factory.Services.CreateScope();
        var db = scope.ServiceProvider.GetRequiredService<GdjeIdesContext>();

        var korCount = db.Korisnici.Count();
        var dogCount = db.Dogadjaji.Count();
        var tipCount = db.TipoviKarata.Count();
        var mjeCount = db.Mjesta.Count();

        korCount.Should().BeGreaterThan(0, "treba biti seed-ano");
        dogCount.Should().BeGreaterThan(0);
        tipCount.Should().BeGreaterThan(0);
        mjeCount.Should().BeGreaterThan(0);
    }
}
