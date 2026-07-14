using System.ComponentModel.DataAnnotations;

namespace GdjeIdes.Model.Requests;

public class RecenzijeInsertRequest
{
    [Required(ErrorMessage = "Događaj je obavezan")]
    public int DogadjajId { get; set; }

    [Required(ErrorMessage = "Ocjena je obavezna")]
    [Range(1, 5, ErrorMessage = "Ocjena mora biti između 1 i 5")]
    public int Ocjena { get; set; }

    [StringLength(2000, ErrorMessage = "Tekst recenzije može imati najviše 2000 karaktera")]
    public string? Tekst { get; set; }

    public string? FotografijeUrls { get; set; }
    public bool Preporucuje { get; set; }
}
