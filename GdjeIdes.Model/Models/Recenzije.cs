namespace GdjeIdes.Model.Models;

public class Recenzije
{
    public int Id { get; set; }
    public int KorisnikId { get; set; }
    public int DogadjajId { get; set; }
    public int Ocjena { get; set; } // 1-5 zvjezdica
    public string? Tekst { get; set; }
    public string? FotografijeUrls { get; set; } // JSON array
    public bool Preporucuje { get; set; }
    public DateTime DatumKreiranja { get; set; }
    public int BrojLajkova { get; set; }
    public int BrojKomentara { get; set; }
    public bool IsHidden { get; set; }

    // Navigation properties
    public virtual Korisnici Korisnik { get; set; } = null!;
    public virtual Dogadjaji Dogadjaj { get; set; } = null!;
}
