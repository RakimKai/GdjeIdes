namespace GdjeIdes.Model.SearchObjects;

public class NarudzbeSearchObject : BaseSearchObject
{
    public int? KorisnikId { get; set; }
    public string? BrojNarudzbe { get; set; }
    public string? Status { get; set; }
    public DateTime? DatumOd { get; set; }
    public DateTime? DatumDo { get; set; }
    public bool IncludeStavke { get; set; }
}
