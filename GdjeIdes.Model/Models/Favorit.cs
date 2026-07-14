namespace GdjeIdes.Model.Models;

public class Favorit
{
    public int Id { get; set; }
    public int KorisnikId { get; set; }
    public int DogadjajId { get; set; }
    public DateTime DatumDodavanja { get; set; }

    // Navigation properties
    public virtual Korisnici Korisnik { get; set; } = null!;
    public virtual Dogadjaji Dogadjaj { get; set; } = null!;
}
