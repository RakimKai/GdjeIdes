namespace GdjeIdes.Model.Models;

public class RecenzijaKomentar
{
    public int Id { get; set; }
    public int RecenzijaId { get; set; }
    public int KorisnikId { get; set; }
    public string Tekst { get; set; } = null!;
    public DateTime DatumKreiranja { get; set; }

    public virtual Recenzije Recenzija { get; set; } = null!;
    public virtual Korisnici Korisnik { get; set; } = null!;
}
