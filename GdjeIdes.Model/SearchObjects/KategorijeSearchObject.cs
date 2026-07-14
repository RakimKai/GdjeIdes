namespace GdjeIdes.Model.SearchObjects;

public class KategorijeSearchObject : BaseSearchObject
{
    public string? Naziv { get; set; }
    public int? ParentId { get; set; }
    public bool? SamoRootKategorije { get; set; }
    public bool IncludePodKategorije { get; set; }
}
