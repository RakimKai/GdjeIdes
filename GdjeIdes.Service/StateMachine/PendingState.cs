using System.Text;
using GdjeIdes.Model.Messages;
using GdjeIdes.Model.Models;
using GdjeIdes.Service.Interfaces;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.DependencyInjection;

namespace GdjeIdes.Service.StateMachine;

public class PendingState : BaseNarudzbaState
{
    public PendingState(IServiceProvider serviceProvider) : base(serviceProvider) { }

    public override async Task<Narudzbe> PotvrdiPlacanjeAsync(Narudzbe narudzba, string? sessionId, string? paymentIntentId)
    {
        narudzba.Status = "Paid";
        narudzba.StripeSessionId = sessionId ?? narudzba.StripeSessionId;
        narudzba.StripePaymentIntentId = paymentIntentId ?? narudzba.StripePaymentIntentId;

        var stavke = await Context.NarudzbeStavke
            .Include(s => s.TipKarte).ThenInclude(t => t.Dogadjaj)
            .Where(s => s.NarudzbaId == narudzba.Id)
            .ToListAsync();

        var qrService = ServiceProvider.GetRequiredService<IQRCodeService>();
        var noveKarte = new List<Karte>();

        foreach (var stavka in stavke)
        {
            stavka.TipKarte.ProdanoKarata += stavka.Kolicina;

            for (int i = 0; i < stavka.Kolicina; i++)
            {
                var karta = new Karte
                {
                    NarudzbaStavkaId = stavka.Id,
                    QRKod = qrService.GenerirajKod(),
                    IsKoristena = false
                };
                Context.Karte.Add(karta);
                noveKarte.Add(karta);
            }
        }

        var dogadjajIds = stavke.Select(s => s.TipKarte.DogadjajId).Distinct().ToList();
        var dogadjaji = await Context.Dogadjaji.Where(d => dogadjajIds.Contains(d.Id)).ToListAsync();
        foreach (var dogadjaj in dogadjaji)
        {
            var brojZaDogadjaj = stavke.Where(s => s.TipKarte.DogadjajId == dogadjaj.Id).Sum(s => s.Kolicina);
            dogadjaj.BrojProdanihKarata += brojZaDogadjaj;
        }

        await Context.SaveChangesAsync();

        await PosaljiPotvrdu(narudzba, stavke, noveKarte);

        return narudzba;
    }

    public override async Task<Narudzbe> OtkaziAsync(Narudzbe narudzba)
    {
        narudzba.Status = "Cancelled";
        await Context.SaveChangesAsync();
        return narudzba;
    }

    private async Task PosaljiPotvrdu(Narudzbe narudzba, List<NarudzbeStavke> stavke, List<Karte> karte)
    {
        var publisher = ServiceProvider.GetService<IEmailPublisher>();
        if (publisher == null) return;

        var korisnik = await Context.Korisnici.FindAsync(narudzba.KorisnikId);
        if (korisnik == null || string.IsNullOrWhiteSpace(korisnik.Email)) return;

        var sb = new StringBuilder();
        sb.AppendLine($"<h2>Hvala na kupovini, {korisnik.Ime}!</h2>");
        sb.AppendLine($"<p>Vaša narudžba <b>{narudzba.BrojNarudzbe}</b> je uspješno plaćena.</p>");
        sb.AppendLine("<table cellpadding='6' cellspacing='0' border='1' style='border-collapse:collapse'>");
        sb.AppendLine("<tr><th>Događaj</th><th>Tip karte</th><th>Količina</th><th>Cijena</th></tr>");
        foreach (var s in stavke)
        {
            sb.AppendLine($"<tr><td>{s.TipKarte.Dogadjaj.Naziv}</td><td>{s.TipKarte.Naziv}</td><td>{s.Kolicina}</td><td>{s.Ukupno:N2} KM</td></tr>");
        }
        sb.AppendLine("</table>");
        sb.AppendLine($"<p><b>Ukupno: {narudzba.UkupanIznos:N2} KM</b></p>");
        sb.AppendLine("<p>Vaše karte (QR kodovi):</p><ul>");
        foreach (var k in karte) sb.AppendLine($"<li><code>{k.QRKod}</code></li>");
        sb.AppendLine("</ul>");

        await publisher.PublishAsync(new EmailMessage
        {
            To = korisnik.Email,
            Subject = $"Potvrda narudžbe {narudzba.BrojNarudzbe} - GdjeIdes",
            Body = sb.ToString(),
            IsHtml = true
        });
    }
}
