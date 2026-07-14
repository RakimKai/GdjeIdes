namespace GdjeIdes.Model.SearchObjects;

public class VijestiSearchObject : BaseSearchObject
{
    public string? Naslov { get; set; }
    public string? Status { get; set; }
    public int? AutorId { get; set; }
    public bool IncludeAutor { get; set; }
}
