namespace GdjeIdes.Model.Models;

public class Izvodjaci
{
    public int Id { get; set; }
    public string Ime { get; set; } = null!;
    public string? Biografija { get; set; }
    public string? Zanr { get; set; }
    public byte[]? Slika { get; set; }
    public string? HeroSlika { get; set; }
    public int BrojPratitelja { get; set; }
    public decimal ProsjecnaOcjena { get; set; }
    public string? InstagramUrl { get; set; }
    public string? YouTubeUrl { get; set; }
    public string? SpotifyUrl { get; set; }

    // Navigation properties
    public virtual ICollection<DogadjajiIzvodjaci> DogadjajiIzvodjaci { get; set; } = new List<DogadjajiIzvodjaci>();
    public virtual ICollection<PratiteljIzvodjaca> Pratitelji { get; set; } = new List<PratiteljIzvodjaca>();
}
