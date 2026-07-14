namespace GdjeIdes.Model.SearchObjects;

public class DogadjajiSearchObject : BaseSearchObject
{
    public string? Naziv { get; set; }
    public int? KategorijaId { get; set; }
    public int? MjestoId { get; set; }
    public int? OrganizatorId { get; set; }
    public int? IzvodjacId { get; set; }
    public string? Grad { get; set; }
    public DateTime? DatumOd { get; set; }
    public DateTime? DatumDo { get; set; }
    public decimal? CijenaOd { get; set; }
    public decimal? CijenaDo { get; set; }
    public string? Status { get; set; }
    public bool? IsFeatured { get; set; }
    public bool IncludeKategorije { get; set; } = true;
    public bool IncludeIzvodjaci { get; set; } = true;
    public bool IncludeMjesto { get; set; } = true;
    public bool IncludeOrganizator { get; set; } = true;
    public string? OrderBy { get; set; } // Datum, Cijena, Popularnost
    public bool OrderDescending { get; set; }
    public string? SortBy { get; set; } // datum-asc, datum-desc, cijena-asc, cijena-desc, popularnost
    public int? PosjeceniOd { get; set; } // filter: dogadjaji koje je user posjetio (Paid + datum prosao)
}
