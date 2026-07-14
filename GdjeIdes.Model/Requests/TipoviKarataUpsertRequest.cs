using System.ComponentModel.DataAnnotations;

namespace GdjeIdes.Model.Requests;

public class TipoviKarataUpsertRequest
{
    [Required(ErrorMessage = "Događaj je obavezan")]
    public int DogadjajId { get; set; }

    [Required(ErrorMessage = "Naziv je obavezan")]
    [StringLength(100, MinimumLength = 2, ErrorMessage = "Naziv mora imati između 2 i 100 karaktera")]
    public string Naziv { get; set; } = null!;

    public string? Opis { get; set; }

    [Required(ErrorMessage = "Cijena je obavezna")]
    [Range(0.01, double.MaxValue, ErrorMessage = "Cijena mora biti veća od 0")]
    public decimal Cijena { get; set; }

    [Required(ErrorMessage = "Ukupan broj karata je obavezan")]
    [Range(1, int.MaxValue, ErrorMessage = "Broj karata mora biti veći od 0")]
    public int UkupnoKarata { get; set; }

    public string? Boja { get; set; }
}
