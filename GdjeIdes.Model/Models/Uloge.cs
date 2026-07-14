namespace GdjeIdes.Model.Models;

public class Uloge
{
    public int Id { get; set; }
    public string Naziv { get; set; } = null!;
    public string? Opis { get; set; }

    // Navigation properties
    public virtual ICollection<KorisniciUloge> KorisniciUloge { get; set; } = new List<KorisniciUloge>();
}
