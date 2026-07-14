using System.ComponentModel.DataAnnotations;

namespace GdjeIdes.Model.Requests;

public class KorisniciInsertRequest
{
    [Required(ErrorMessage = "Ime je obavezno")]
    [StringLength(50, MinimumLength = 2, ErrorMessage = "Ime mora imati između 2 i 50 karaktera")]
    public string Ime { get; set; } = null!;

    [Required(ErrorMessage = "Prezime je obavezno")]
    [StringLength(50, MinimumLength = 2, ErrorMessage = "Prezime mora imati između 2 i 50 karaktera")]
    public string Prezime { get; set; } = null!;

    [Required(ErrorMessage = "Email je obavezan")]
    [EmailAddress(ErrorMessage = "Neispravan format email adrese")]
    public string Email { get; set; } = null!;

    [Required(ErrorMessage = "Korisničko ime je obavezno")]
    [StringLength(30, MinimumLength = 3, ErrorMessage = "Korisničko ime mora imati između 3 i 30 karaktera")]
    public string KorisnickoIme { get; set; } = null!;

    [Required(ErrorMessage = "Lozinka je obavezna")]
    [StringLength(50, MinimumLength = 6, ErrorMessage = "Lozinka mora imati najmanje 6 karaktera")]
    public string Lozinka { get; set; } = null!;

    [Required(ErrorMessage = "Potvrda lozinke je obavezna")]
    [Compare("Lozinka", ErrorMessage = "Lozinke se ne poklapaju")]
    public string LozinkaPotvrda { get; set; } = null!;

    public string? Telefon { get; set; }
    public byte[]? Slika { get; set; }
    public string? Lokacija { get; set; }
}
