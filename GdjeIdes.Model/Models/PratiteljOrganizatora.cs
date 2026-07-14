namespace GdjeIdes.Model.Models;

public class PratiteljOrganizatora
{
    public int Id { get; set; }
    public int KorisnikId { get; set; }
    public int OrganizatorId { get; set; }
    public DateTime DatumPracenja { get; set; }

    // Navigation properties
    public virtual Korisnici Korisnik { get; set; } = null!;
    public virtual Organizatori Organizator { get; set; } = null!;
}
