namespace GdjeIdes.Model.DTOs;

public class RecenzijaKomentarDTO
{
    public int Id { get; set; }
    public int KorisnikId { get; set; }
    public string Tekst { get; set; } = null!;
    public string KorisnikIme { get; set; } = null!;
    public DateTime Datum { get; set; }
}
