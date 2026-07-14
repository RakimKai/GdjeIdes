namespace GdjeIdes.Model.SearchObjects;

public class KorisniciSearchObject : BaseSearchObject
{
    public string? Ime { get; set; }
    public string? Prezime { get; set; }
    public string? Email { get; set; }
    public string? KorisnickoIme { get; set; }
    public bool? IsDeleted { get; set; }
    public bool? IsPremium { get; set; }
    public string? Lokacija { get; set; }
    public bool IncludeUloge { get; set; }
}
