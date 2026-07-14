namespace GdjeIdes.Model.Models;

public class Dogadjaji
{
    public int Id { get; set; }
    public string Naziv { get; set; } = null!;
    public string? KratakOpis { get; set; }
    public string? Opis { get; set; }
    public DateTime Datum { get; set; }
    public TimeSpan Vrijeme { get; set; }
    public int? Trajanje { get; set; } // u minutama
    public string? PosterPath { get; set; }
    public string? GalerijaUrls { get; set; } // JSON array
    public int MjestoId { get; set; }
    public int OrganizatorId { get; set; }
    public string Status { get; set; } = "Aktivan"; // Aktivan, Nacrt, Završen, Otkazan
    public decimal? MinCijena { get; set; }
    public decimal? MaxCijena { get; set; }
    public int BrojProdanihKarata { get; set; }
    public decimal ProsjecnaOcjena { get; set; }
    public int BrojOcjena { get; set; }
    public int BrojPregleda { get; set; }
    public DateTime DatumKreiranja { get; set; }
    public bool IsFeatured { get; set; }

    // Navigation properties
    public virtual Mjesta Mjesto { get; set; } = null!;
    public virtual Organizatori Organizator { get; set; } = null!;
    public virtual ICollection<DogadjajiKategorije> DogadjajiKategorije { get; set; } = new List<DogadjajiKategorije>();
    public virtual ICollection<DogadjajiIzvodjaci> DogadjajiIzvodjaci { get; set; } = new List<DogadjajiIzvodjaci>();
    public virtual ICollection<TipoviKarata> TipoviKarata { get; set; } = new List<TipoviKarata>();
    public virtual ICollection<Recenzije> Recenzije { get; set; } = new List<Recenzije>();
}
