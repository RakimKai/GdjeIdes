namespace GdjeIdes.Model.DTOs;

public class PratiteljKorisnikDTO
{
    public int Id { get; set; }
    public int KorisnikId { get; set; }
    public int PratiteljId { get; set; }
    public DateTime DatumPracenja { get; set; }
    public KorisnikDTO? Korisnik { get; set; }
    public KorisnikDTO? Pratitelj { get; set; }
}

public class PratiteljIzvodjacaDTO
{
    public int Id { get; set; }
    public int KorisnikId { get; set; }
    public int IzvodjacId { get; set; }
    public DateTime DatumPracenja { get; set; }
    public IzvodjacDTO? Izvodjac { get; set; }
}

public class PratiteljOrganizatoraDTO
{
    public int Id { get; set; }
    public int KorisnikId { get; set; }
    public int OrganizatorId { get; set; }
    public DateTime DatumPracenja { get; set; }
    public OrganizatorDTO? Organizator { get; set; }
}
