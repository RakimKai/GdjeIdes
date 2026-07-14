namespace GdjeIdes.Model.DTOs;

public class IzvodjacDTO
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
    public int BrojPredstojecihDogadjaja { get; set; }
}
