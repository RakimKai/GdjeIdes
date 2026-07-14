namespace GdjeIdes.Model.Models;

public class KorisniciUloge
{
    public int KorisnikId { get; set; }
    public int UlogaId { get; set; }
    public DateTime DatumDodjele { get; set; }

    // Navigation properties
    public virtual Korisnici Korisnik { get; set; } = null!;
    public virtual Uloge Uloga { get; set; } = null!;
}
