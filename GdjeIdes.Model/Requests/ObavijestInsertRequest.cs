using System.ComponentModel.DataAnnotations;

namespace GdjeIdes.Model.Requests;

public class ObavijestInsertRequest
{
    [Required]
    public int PrimateljId { get; set; }

    [Required]
    public string Tip { get; set; } = null!;

    [Required]
    public string Naslov { get; set; } = null!;

    public string? Poruka { get; set; }
    public string? ActionUrl { get; set; }
    public int? RelatedEntityId { get; set; }
}
