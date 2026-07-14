using System.ComponentModel.DataAnnotations;

namespace GdjeIdes.Model.Requests;

public class KorisniciUpdateRequest
{
    [StringLength(50, MinimumLength = 2, ErrorMessage = "Ime mora imati između 2 i 50 karaktera")]
    public string? Ime { get; set; }

    [StringLength(50, MinimumLength = 2, ErrorMessage = "Prezime mora imati između 2 i 50 karaktera")]
    public string? Prezime { get; set; }

    [EmailAddress(ErrorMessage = "Neispravan format email adrese")]
    public string? Email { get; set; }

    public string? Telefon { get; set; }
    public byte[]? Slika { get; set; }
    public string? Lokacija { get; set; }
}
