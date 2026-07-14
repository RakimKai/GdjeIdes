namespace GdjeIdes.Model.Models;

public class TipoviKarata
{
    public int Id { get; set; }
    public int DogadjajId { get; set; }
    public string Naziv { get; set; } = null!; // VIP, Parter, Tribina A, Studentska...
    public string? Opis { get; set; }
    public decimal Cijena { get; set; }
    public int UkupnoKarata { get; set; }
    public int ProdanoKarata { get; set; }
    public string? Boja { get; set; } // Za vizualni prikaz zona

    // Navigation properties
    public virtual Dogadjaji Dogadjaj { get; set; } = null!;
    public virtual ICollection<NarudzbeStavke> NarudzbeStavke { get; set; } = new List<NarudzbeStavke>();
}
