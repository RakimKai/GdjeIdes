namespace GdjeIdes.Model.Models;

public class Mjesta
{
    public int Id { get; set; }
    public string Naziv { get; set; } = null!;
    public string Adresa { get; set; } = null!;
    public string Grad { get; set; } = null!;
    public int Kapacitet { get; set; }
    public double? Latitude { get; set; }
    public double? Longitude { get; set; }
    public byte[]? Slika { get; set; }
    public string? HeroSlika { get; set; }
    public bool ImaPristupZaInvalide { get; set; }
    public bool ImaParking { get; set; }
    public bool ImaHranu { get; set; }
    public bool ImaBar { get; set; }
    public string? Opis { get; set; }
    public decimal ProsjecnaOcjena { get; set; }
    public int BrojRecenzija { get; set; }

    // Navigation properties
    public virtual ICollection<Dogadjaji> Dogadjaji { get; set; } = new List<Dogadjaji>();
}
