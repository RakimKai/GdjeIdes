namespace GdjeIdes.Model.Models;

public class Obavijesti
{
    public int Id { get; set; }
    public int PrimateljId { get; set; }
    public string Tip { get; set; } = null!; // NoviDogadjaj, Podsjetnik, PotvrdenaNarudzba, CijenaSpustena, NoviPratitelj, LajkRecenzije
    public string Naslov { get; set; } = null!;
    public string? Poruka { get; set; }
    public string? ActionUrl { get; set; }
    public int? RelatedEntityId { get; set; }
    public DateTime DatumKreiranja { get; set; }
    public bool IsRead { get; set; }

    // Navigation properties
    public virtual Korisnici Primatelj { get; set; } = null!;
}
