namespace GdjeIdes.Model.Models;

public class Karte
{
    public int Id { get; set; }
    public int NarudzbaStavkaId { get; set; }
    public string QRKod { get; set; } = null!; // Jedinstveni kod za skeniranje
    public bool IsKoristena { get; set; }
    public DateTime? DatumKoristenja { get; set; }

    // Navigation properties
    public virtual NarudzbeStavke NarudzbaStavka { get; set; } = null!;
}
