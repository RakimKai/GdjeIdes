using System.ComponentModel.DataAnnotations;

namespace GdjeIdes.Model.Requests;

public class NarudzbaInsertRequest
{
    public string? PromoKod { get; set; }

    [Required(ErrorMessage = "Stavke su obavezne")]
    [MinLength(1, ErrorMessage = "Narudžba mora imati najmanje jednu stavku")]
    public List<NarudzbaStavkaRequest> Stavke { get; set; } = new();
}

public class NarudzbaStavkaRequest
{
    [Required(ErrorMessage = "Tip karte je obavezan")]
    public int TipKarteId { get; set; }

    [Required(ErrorMessage = "Količina je obavezna")]
    [Range(1, 10, ErrorMessage = "Količina mora biti između 1 i 10")]
    public int Kolicina { get; set; }
}
