namespace GdjeIdes.Model.DTOs;

public class KategorijaDTO
{
    public int Id { get; set; }
    public string Naziv { get; set; } = null!;
    public string? Ikona { get; set; }
    public int? ParentId { get; set; }
    public List<KategorijaDTO> PodKategorije { get; set; } = new();
}
