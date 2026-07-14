namespace GdjeIdes.Model.SearchObjects;

public class PrijaveSearchObject : BaseSearchObject
{
    public int? PrijavioId { get; set; }
    public int? RecenzijaId { get; set; }
    public string? Status { get; set; }
    public string? Razlog { get; set; }
    public bool IncludeDetalji { get; set; }
}
