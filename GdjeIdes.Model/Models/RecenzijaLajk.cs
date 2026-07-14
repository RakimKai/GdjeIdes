namespace GdjeIdes.Model.Models;

public class RecenzijaLajk
{
    public int Id { get; set; }
    public int RecenzijaId { get; set; }
    public int KorisnikId { get; set; }
    public DateTime DatumLajkovanja { get; set; }

    public virtual Recenzije Recenzija { get; set; } = null!;
    public virtual Korisnici Korisnik { get; set; } = null!;
}
