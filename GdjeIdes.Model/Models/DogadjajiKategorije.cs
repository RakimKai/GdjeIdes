namespace GdjeIdes.Model.Models;

public class DogadjajiKategorije
{
    public int DogadjajId { get; set; }
    public int KategorijaId { get; set; }

    // Navigation properties
    public virtual Dogadjaji Dogadjaj { get; set; } = null!;
    public virtual Kategorije Kategorija { get; set; } = null!;
}
