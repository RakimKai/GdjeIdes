namespace GdjeIdes.Model.Models;

public class NarudzbeStavke
{
    public int Id { get; set; }
    public int NarudzbaId { get; set; }
    public int TipKarteId { get; set; }
    public int Kolicina { get; set; }
    public decimal CijenaPoKomadu { get; set; }
    public decimal Ukupno { get; set; }

    // Navigation properties
    public virtual Narudzbe Narudzba { get; set; } = null!;
    public virtual TipoviKarata TipKarte { get; set; } = null!;
    public virtual ICollection<Karte> Karte { get; set; } = new List<Karte>();
}
