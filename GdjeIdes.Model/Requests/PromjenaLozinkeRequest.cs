using System.ComponentModel.DataAnnotations;

namespace GdjeIdes.Model.Requests;

public class PromjenaLozinkeRequest
{
    [Required(ErrorMessage = "Stara lozinka je obavezna")]
    public string StaraLozinka { get; set; } = null!;

    [Required(ErrorMessage = "Nova lozinka je obavezna")]
    [StringLength(50, MinimumLength = 6, ErrorMessage = "Lozinka mora imati najmanje 6 karaktera")]
    public string NovaLozinka { get; set; } = null!;

    [Required(ErrorMessage = "Potvrda lozinke je obavezna")]
    [Compare("NovaLozinka", ErrorMessage = "Lozinke se ne poklapaju")]
    public string NovaLozinkaPotvrda { get; set; } = null!;
}
