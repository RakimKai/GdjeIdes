namespace GdjeIdes.Model.Models;

public class Pratitelji
{
    public int Id { get; set; }
    public int KorisnikId { get; set; } // Korisnik koji je praćen
    public int PratiteljId { get; set; } // Korisnik koji prati
    public DateTime DatumPracenja { get; set; }

    // Navigation properties
    public virtual Korisnici Korisnik { get; set; } = null!;
    public virtual Korisnici Pratitelj { get; set; } = null!;
}
