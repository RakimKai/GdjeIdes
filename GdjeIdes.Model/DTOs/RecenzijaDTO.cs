namespace GdjeIdes.Model.DTOs;

public class RecenzijaDTO
{
    public int Id { get; set; }
    public int KorisnikId { get; set; }
    public int DogadjajId { get; set; }
    public int Ocjena { get; set; }
    public string? Tekst { get; set; }
    public string? FotografijeUrls { get; set; }
    public bool Preporucuje { get; set; }
    public DateTime DatumKreiranja { get; set; }
    public int BrojLajkova { get; set; }
    public int BrojKomentara { get; set; }
    public bool JeLajkovana { get; set; }

    // Related entities
    public KorisnikDTO? Korisnik { get; set; }
    public DogadjajDTO? Dogadjaj { get; set; }
}
