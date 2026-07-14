namespace GdjeIdes.Model.Models;

public class Korisnici
{
    public int Id { get; set; }
    public string Ime { get; set; } = null!;
    public string Prezime { get; set; } = null!;
    public string Email { get; set; } = null!;
    public string KorisnickoIme { get; set; } = null!;
    public string LozinkaHash { get; set; } = null!;
    public string LozinkaSalt { get; set; } = null!;
    public string? Telefon { get; set; }
    public byte[]? Slika { get; set; }
    public DateTime DatumRegistracije { get; set; }
    public bool IsPremium { get; set; }
    public bool IsDeleted { get; set; }
    public string? Lokacija { get; set; }
    public string? StripeCustomerId { get; set; }

    // Navigation properties
    public virtual ICollection<KorisniciUloge> KorisniciUloge { get; set; } = new List<KorisniciUloge>();
    public virtual ICollection<Narudzbe> Narudzbe { get; set; } = new List<Narudzbe>();
    public virtual ICollection<Recenzije> Recenzije { get; set; } = new List<Recenzije>();
    public virtual ICollection<Pratitelji> Pratitelji { get; set; } = new List<Pratitelji>();
    public virtual ICollection<Pratitelji> Praceni { get; set; } = new List<Pratitelji>();
    public virtual ICollection<PratiteljIzvodjaca> PraceniIzvodjaci { get; set; } = new List<PratiteljIzvodjaca>();
    public virtual ICollection<PratiteljOrganizatora> PraceniOrganizatori { get; set; } = new List<PratiteljOrganizatora>();
    public virtual ICollection<Obavijesti> Obavijesti { get; set; } = new List<Obavijesti>();
}
