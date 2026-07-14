using System.ComponentModel.DataAnnotations;

namespace GdjeIdes.Model.Requests;

public class OrganizatoriUpsertRequest
{
    [Required(ErrorMessage = "Naziv je obavezan")]
    [StringLength(200, MinimumLength = 2, ErrorMessage = "Naziv mora imati između 2 i 200 karaktera")]
    public string Naziv { get; set; } = null!;

    public string? Opis { get; set; }
    public byte[]? Logo { get; set; }
    public string? Grad { get; set; }
    public bool IsVerifikovan { get; set; }
    public bool IsTopOrganizator { get; set; }

    [EmailAddress(ErrorMessage = "Neispravan format email adrese")]
    public string? KontaktEmail { get; set; }

    public string? KontaktTelefon { get; set; }

    [Url(ErrorMessage = "Neispravan URL format")]
    public string? WebStranica { get; set; }

    public int? KorisnikId { get; set; }
}
