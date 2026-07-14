namespace GdjeIdes.Model.SearchObjects;

public class OrganizatoriSearchObject : BaseSearchObject
{
    public string? Naziv { get; set; }
    public string? Grad { get; set; }
    public bool? IsVerifikovan { get; set; }
    public bool? IsTopOrganizator { get; set; }
}
