namespace GdjeIdes.Model.SearchObjects;

public class IzvodjaciSearchObject : BaseSearchObject
{
    public string? Ime { get; set; }
    public string? Zanr { get; set; }
    public string? OrderBy { get; set; } // Ime, BrojPratitelja, Ocjena
    public bool OrderDescending { get; set; }
}
