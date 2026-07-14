namespace GdjeIdes.Model.DTOs;

public class VijestDTO
{
    public int Id { get; set; }
    public string Naslov { get; set; } = null!;
    public string? KratakOpis { get; set; }
    public string? Sadrzaj { get; set; }
    public string? FeaturedSlika { get; set; }
    public string? SlikaPath { get; set; }
    public string Status { get; set; } = null!;
    public DateTime DatumObjave { get; set; }
    public int AutorId { get; set; }
    public KorisnikDTO? Autor { get; set; }
}
