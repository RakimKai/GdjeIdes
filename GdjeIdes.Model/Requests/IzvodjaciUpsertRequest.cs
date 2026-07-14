using System.ComponentModel.DataAnnotations;

namespace GdjeIdes.Model.Requests;

public class IzvodjaciUpsertRequest
{
    [Required(ErrorMessage = "Ime je obavezno")]
    [StringLength(200, MinimumLength = 2, ErrorMessage = "Ime mora imati između 2 i 200 karaktera")]
    public string Ime { get; set; } = null!;

    public string? Biografija { get; set; }
    public string? Zanr { get; set; }
    public byte[]? Slika { get; set; }
    public string? HeroSlika { get; set; }
    public string? InstagramUrl { get; set; }
    public string? YouTubeUrl { get; set; }
    public string? SpotifyUrl { get; set; }
}
