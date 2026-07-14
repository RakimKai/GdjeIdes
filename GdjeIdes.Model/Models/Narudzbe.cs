namespace GdjeIdes.Model.Models;

public class Narudzbe
{
    public int Id { get; set; }
    public string BrojNarudzbe { get; set; } = null!; // GIE-2026-A4F7B2
    public int KorisnikId { get; set; }
    public DateTime DatumNarudzbe { get; set; }
    public decimal Medjuzbir { get; set; }
    public decimal NaknadaZaUslugu { get; set; }
    public decimal UkupanIznos { get; set; }
    public string Status { get; set; } = "Pending"; // Pending, Paid, Refunded, Cancelled
    public string? StripePaymentIntentId { get; set; }
    public string? StripeSessionId { get; set; }
    public string? PromoKod { get; set; }

    // Navigation properties
    public virtual Korisnici Korisnik { get; set; } = null!;
    public virtual ICollection<NarudzbeStavke> Stavke { get; set; } = new List<NarudzbeStavke>();
}
