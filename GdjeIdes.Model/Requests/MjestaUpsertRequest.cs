using System.ComponentModel.DataAnnotations;

namespace GdjeIdes.Model.Requests;

public class MjestaUpsertRequest
{
    [Required(ErrorMessage = "Naziv je obavezan")]
    [StringLength(200, MinimumLength = 2, ErrorMessage = "Naziv mora imati između 2 i 200 karaktera")]
    public string Naziv { get; set; } = null!;

    [Required(ErrorMessage = "Adresa je obavezna")]
    [StringLength(300)]
    public string Adresa { get; set; } = null!;

    [Required(ErrorMessage = "Grad je obavezan")]
    [StringLength(100)]
    public string Grad { get; set; } = null!;

    [Required(ErrorMessage = "Kapacitet je obavezan")]
    [Range(1, int.MaxValue, ErrorMessage = "Kapacitet mora biti veći od 0")]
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
}
