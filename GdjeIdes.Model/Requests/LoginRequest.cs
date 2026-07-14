using System.ComponentModel.DataAnnotations;

namespace GdjeIdes.Model.Requests;

public class LoginRequest
{
    [Required(ErrorMessage = "Korisničko ime je obavezno")]
    public string KorisnickoIme { get; set; } = null!;

    [Required(ErrorMessage = "Lozinka je obavezna")]
    public string Lozinka { get; set; } = null!;
}
