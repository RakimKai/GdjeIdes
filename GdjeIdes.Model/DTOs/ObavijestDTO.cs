namespace GdjeIdes.Model.DTOs;

public class ObavijestDTO
{
    public int Id { get; set; }
    public int PrimateljId { get; set; }
    public string Tip { get; set; } = null!;
    public string Naslov { get; set; } = null!;
    public string? Poruka { get; set; }
    public string? ActionUrl { get; set; }
    public int? RelatedEntityId { get; set; }
    public DateTime DatumKreiranja { get; set; }
    public bool IsRead { get; set; }
}
