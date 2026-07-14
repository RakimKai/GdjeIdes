namespace GdjeIdes.Model.SearchObjects;

public class RecenzijeSearchObject : BaseSearchObject
{
    public int? KorisnikId { get; set; }
    public int? DogadjajId { get; set; }
    public int? OcjenaOd { get; set; }
    public int? OcjenaDo { get; set; }
    public bool? Preporucuje { get; set; }
    public bool? IsHidden { get; set; }
    public bool IncludeKorisnik { get; set; }
    public bool IncludeDogadjaj { get; set; }
    public string? OrderBy { get; set; } // Datum, Ocjena, BrojLajkova
    public bool OrderDescending { get; set; }
}
