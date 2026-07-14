namespace GdjeIdes.Model.DTOs;

public class KartaValidationDTO
{
    public bool IsValjana { get; set; }
    public string Poruka { get; set; } = null!;
    public KartaDTO? Karta { get; set; }
    public string? NazivDogadjaja { get; set; }
    public DateTime? DatumDogadjaja { get; set; }
    public string? NazivMjesta { get; set; }
    public string? TipKarte { get; set; }
    public string? VlasnikIme { get; set; }
}
