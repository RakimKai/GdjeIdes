namespace GdjeIdes.Model.Models;

public class PratiteljIzvodjaca
{
    public int Id { get; set; }
    public int KorisnikId { get; set; }
    public int IzvodjacId { get; set; }
    public DateTime DatumPracenja { get; set; }

    // Navigation properties
    public virtual Korisnici Korisnik { get; set; } = null!;
    public virtual Izvodjaci Izvodjac { get; set; } = null!;
}
