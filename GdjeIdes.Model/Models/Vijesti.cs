namespace GdjeIdes.Model.Models;

public class Vijesti
{
    public int Id { get; set; }
    public string Naslov { get; set; } = null!;
    public string? KratakOpis { get; set; }
    public string? Sadrzaj { get; set; }
    public string? FeaturedSlika { get; set; }
    public string? SlikaPath { get; set; }
    public string Status { get; set; } = "Objavljen"; // Objavljen, Nacrt
    public DateTime DatumObjave { get; set; }
    public int AutorId { get; set; }

    // Navigation properties
    public virtual Korisnici Autor { get; set; } = null!;
}
