namespace GdjeIdes.Model.SearchObjects;

public class ObavijestiSearchObject : BaseSearchObject
{
    public int? PrimateljId { get; set; }
    public string? Tip { get; set; }
    public bool? IsRead { get; set; }
}
