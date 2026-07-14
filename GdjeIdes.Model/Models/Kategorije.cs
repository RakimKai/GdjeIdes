namespace GdjeIdes.Model.Models;

public class Kategorije
{
    public int Id { get; set; }
    public string Naziv { get; set; } = null!;
    public string? Ikona { get; set; }
    public int? ParentId { get; set; }

    // Navigation properties
    public virtual Kategorije? Parent { get; set; }
    public virtual ICollection<Kategorije> PodKategorije { get; set; } = new List<Kategorije>();
    public virtual ICollection<DogadjajiKategorije> DogadjajiKategorije { get; set; } = new List<DogadjajiKategorije>();
}
