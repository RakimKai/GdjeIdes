using System.ComponentModel.DataAnnotations;

namespace GdjeIdes.Model.Requests;

public class DogadjajiUpdateRequest
{
    [StringLength(200, MinimumLength = 3, ErrorMessage = "Naziv mora imati između 3 i 200 karaktera")]
    public string? Naziv { get; set; }

    [StringLength(500)]
    public string? KratakOpis { get; set; }

    public string? Opis { get; set; }
    public DateTime? Datum { get; set; }
    public TimeSpan? Vrijeme { get; set; }
    public int? Trajanje { get; set; }
    public string? PosterPath { get; set; }
    public string? GalerijaUrls { get; set; }
    public int? MjestoId { get; set; }
    public string? Status { get; set; }
    public bool? IsFeatured { get; set; }

    public List<int>? KategorijeIds { get; set; }
    public List<int>? IzvodjaciIds { get; set; }
    public List<int>? LineupIzvodjaci { get; set; }
}
