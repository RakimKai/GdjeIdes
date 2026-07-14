namespace GdjeIdes.Model.DTOs;

public class DogadjajDTO
{
    public int Id { get; set; }
    public string Naziv { get; set; } = null!;
    public string? KratakOpis { get; set; }
    public string? Opis { get; set; }
    public DateTime Datum { get; set; }
    public TimeSpan Vrijeme { get; set; }
    public int? Trajanje { get; set; }
    public string? PosterPath { get; set; }
    public string? GalerijaUrls { get; set; }
    public int MjestoId { get; set; }
    public int OrganizatorId { get; set; }
    public string Status { get; set; } = null!;
    public decimal? MinCijena { get; set; }
    public decimal? MaxCijena { get; set; }
    public int BrojProdanihKarata { get; set; }
    public decimal ProsjecnaOcjena { get; set; }
    public int BrojOcjena { get; set; }
    public int BrojPregleda { get; set; }
    public bool IsFeatured { get; set; }
    public bool JeFavorit { get; set; }

    // Related entities
    public MjestoDTO? Mjesto { get; set; }
    public OrganizatorDTO? Organizator { get; set; }
    public List<KategorijaDTO> Kategorije { get; set; } = new();
    public List<IzvodjacDTO> Izvodjaci { get; set; } = new();
}
