using System.ComponentModel.DataAnnotations;

namespace GdjeIdes.Model.Requests;

public class PrijavaInsertRequest
{
    [Required(ErrorMessage = "Recenzija je obavezna")]
    public int RecenzijaId { get; set; }

    [Required(ErrorMessage = "Razlog je obavezan")]
    public string Razlog { get; set; } = null!;

    [StringLength(500)]
    public string? Opis { get; set; }
}
