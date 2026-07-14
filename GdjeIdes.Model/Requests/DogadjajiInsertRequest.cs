using System.ComponentModel.DataAnnotations;

namespace GdjeIdes.Model.Requests;

public class DogadjajiInsertRequest
{
    [Required(ErrorMessage = "Naziv je obavezan")]
    [StringLength(200, MinimumLength = 3, ErrorMessage = "Naziv mora imati između 3 i 200 karaktera")]
    public string Naziv { get; set; } = null!;

    [StringLength(500)]
    public string? KratakOpis { get; set; }

    public string? Opis { get; set; }

    [Required(ErrorMessage = "Datum je obavezan")]
    public DateTime Datum { get; set; }

    [Required(ErrorMessage = "Vrijeme je obavezno")]
    public TimeSpan Vrijeme { get; set; }

    public int? Trajanje { get; set; }
    public string? PosterPath { get; set; }
    public string? GalerijaUrls { get; set; }

    [Required(ErrorMessage = "Mjesto je obavezno")]
    public int MjestoId { get; set; }

    [Required(ErrorMessage = "Organizator je obavezan")]
    public int OrganizatorId { get; set; }

    public string Status { get; set; } = "Aktivan";
    public bool IsFeatured { get; set; }

    public List<int>? KategorijeIds { get; set; }
    public List<int>? IzvodjaciIds { get; set; }
    public List<int>? LineupIzvodjaci { get; set; }
}
