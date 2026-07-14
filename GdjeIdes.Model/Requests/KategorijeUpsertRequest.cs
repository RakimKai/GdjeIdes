using System.ComponentModel.DataAnnotations;

namespace GdjeIdes.Model.Requests;

public class KategorijeUpsertRequest
{
    [Required(ErrorMessage = "Naziv je obavezan")]
    [StringLength(100, MinimumLength = 2, ErrorMessage = "Naziv mora imati između 2 i 100 karaktera")]
    public string Naziv { get; set; } = null!;

    public string? Ikona { get; set; }
    public int? ParentId { get; set; }
}
