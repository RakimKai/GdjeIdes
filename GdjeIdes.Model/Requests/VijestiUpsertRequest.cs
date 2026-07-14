using System.ComponentModel.DataAnnotations;

namespace GdjeIdes.Model.Requests;

public class VijestiUpsertRequest
{
    [Required(ErrorMessage = "Naslov je obavezan")]
    [StringLength(300, MinimumLength = 5, ErrorMessage = "Naslov mora imati između 5 i 300 karaktera")]
    public string Naslov { get; set; } = null!;

    [StringLength(500)]
    public string? KratakOpis { get; set; }

    public string? Sadrzaj { get; set; }
    public string? FeaturedSlika { get; set; }

    public string? SlikaPath { get; set; }

    public string Status { get; set; } = "Objavljen";
}
