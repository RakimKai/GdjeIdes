namespace GdjeIdes.Model.DTOs;

public class KorisnikDTO
{
    public int Id { get; set; }
    public string Ime { get; set; } = null!;
    public string Prezime { get; set; } = null!;
    public string Email { get; set; } = null!;
    public string KorisnickoIme { get; set; } = null!;
    public string? Telefon { get; set; }
    public byte[]? Slika { get; set; }
    public DateTime DatumRegistracije { get; set; }
    public bool IsPremium { get; set; }
    public string? Lokacija { get; set; }
    public List<string> Uloge { get; set; } = new();
    public int BrojKupovina { get; set; }
}
