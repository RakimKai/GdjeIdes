namespace GdjeIdes.Model.Models;

public class Prijave
{
    public int Id { get; set; }
    public int PrijavioId { get; set; }
    public int RecenzijaId { get; set; }
    public string Razlog { get; set; } = null!; // UvredljivSadrzaj, Spam, Klevete, LazneInformacije, Privatnost
    public string? Opis { get; set; }
    public string Status { get; set; } = "NaCekanju"; // NaCekanju, Odobreno, Odbijeno
    public DateTime DatumPrijave { get; set; }
    public int? ObradioId { get; set; }
    public DateTime? DatumObrade { get; set; }

    // Navigation properties
    public virtual Korisnici Prijavio { get; set; } = null!;
    public virtual Recenzije Recenzija { get; set; } = null!;
    public virtual Korisnici? Obradio { get; set; }
}
