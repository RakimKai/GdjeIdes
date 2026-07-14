namespace GdjeIdes.Model.Models;

public class Organizatori
{
    public int Id { get; set; }
    public string Naziv { get; set; } = null!;
    public string? Opis { get; set; }
    public byte[]? Logo { get; set; }
    public string? Grad { get; set; }
    public bool IsVerifikovan { get; set; }
    public bool IsTopOrganizator { get; set; }
    public int BrojDogadjaja { get; set; }
    public int BrojPratitelja { get; set; }
    public decimal ProsjecnaOcjena { get; set; }
    public string? KontaktEmail { get; set; }
    public string? KontaktTelefon { get; set; }
    public string? WebStranica { get; set; }
    public int? KorisnikId { get; set; }

    // Navigation properties
    public virtual Korisnici? Korisnik { get; set; }
    public virtual ICollection<Dogadjaji> Dogadjaji { get; set; } = new List<Dogadjaji>();
    public virtual ICollection<PratiteljOrganizatora> Pratitelji { get; set; } = new List<PratiteljOrganizatora>();
}
