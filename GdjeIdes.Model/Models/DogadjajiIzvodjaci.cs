namespace GdjeIdes.Model.Models;

public class DogadjajiIzvodjaci
{
    public int DogadjajId { get; set; }
    public int IzvodjacId { get; set; }
    public string? Scena { get; set; }
    public TimeSpan? VrijemeNastupa { get; set; }
    public TimeSpan? VrijemeZavrsetka { get; set; }

    // Navigation properties
    public virtual Dogadjaji Dogadjaj { get; set; } = null!;
    public virtual Izvodjaci Izvodjac { get; set; } = null!;
}
