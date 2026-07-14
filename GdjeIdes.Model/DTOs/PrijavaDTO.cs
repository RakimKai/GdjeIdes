namespace GdjeIdes.Model.DTOs;

public class PrijavaDTO
{
    public int Id { get; set; }
    public int PrijavioId { get; set; }
    public int RecenzijaId { get; set; }
    public string Razlog { get; set; } = null!;
    public string? Opis { get; set; }
    public string Status { get; set; } = null!;
    public DateTime DatumPrijave { get; set; }
    public int? ObradioId { get; set; }
    public DateTime? DatumObrade { get; set; }

    public KorisnikDTO? Prijavio { get; set; }
    public RecenzijaDTO? Recenzija { get; set; }
}
