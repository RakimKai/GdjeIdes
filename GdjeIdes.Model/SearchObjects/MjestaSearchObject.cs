namespace GdjeIdes.Model.SearchObjects;

public class MjestaSearchObject : BaseSearchObject
{
    public string? Naziv { get; set; }
    public string? Grad { get; set; }
    public int? KapacitetOd { get; set; }
    public int? KapacitetDo { get; set; }
    public bool? ImaParking { get; set; }
    public bool? ImaPristupZaInvalide { get; set; }
}
