namespace GdjeIdes.Model.SearchObjects;

public class KarteSearchObject : BaseSearchObject
{
    public int? KorisnikId { get; set; }
    public int? NarudzbaId { get; set; }
    public int? DogadjajId { get; set; }
    public string? QRKod { get; set; }
    public bool? IsKoristena { get; set; }
    public bool IncludeDetalji { get; set; }
}
