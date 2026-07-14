using GdjeIdes.Model.Models;
using Microsoft.EntityFrameworkCore;

namespace GdjeIdes.Service.StateMachine;

public class PaidState : BaseNarudzbaState
{
    public PaidState(IServiceProvider serviceProvider) : base(serviceProvider) { }

    public override async Task<Narudzbe> RefundirajAsync(Narudzbe narudzba)
    {
        narudzba.Status = "Refunded";

        var stavke = await Context.NarudzbeStavke
            .Include(s => s.TipKarte)
            .Include(s => s.Karte)
            .Where(s => s.NarudzbaId == narudzba.Id)
            .ToListAsync();

        foreach (var stavka in stavke)
        {
            stavka.TipKarte.ProdanoKarata = Math.Max(0, stavka.TipKarte.ProdanoKarata - stavka.Kolicina);
            Context.Karte.RemoveRange(stavka.Karte);
        }

        var dogadjajIds = stavke.Select(s => s.TipKarte.DogadjajId).Distinct().ToList();
        var dogadjaji = await Context.Dogadjaji.Where(d => dogadjajIds.Contains(d.Id)).ToListAsync();
        foreach (var dogadjaj in dogadjaji)
        {
            var brojZaDogadjaj = stavke.Where(s => s.TipKarte.DogadjajId == dogadjaj.Id).Sum(s => s.Kolicina);
            dogadjaj.BrojProdanihKarata = Math.Max(0, dogadjaj.BrojProdanihKarata - brojZaDogadjaj);
        }

        await Context.SaveChangesAsync();
        return narudzba;
    }
}
