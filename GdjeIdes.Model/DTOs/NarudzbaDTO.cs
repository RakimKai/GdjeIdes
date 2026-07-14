namespace GdjeIdes.Model.DTOs;

public class NarudzbaDTO
{
    public int Id { get; set; }
    public string BrojNarudzbe { get; set; } = null!;
    public int KorisnikId { get; set; }
    public DateTime DatumNarudzbe { get; set; }
    public decimal Medjuzbir { get; set; }
    public decimal NaknadaZaUslugu { get; set; }
    public decimal UkupanIznos { get; set; }
    public string Status { get; set; } = null!;
    public string? PromoKod { get; set; }

    // Related entities
    public KorisnikDTO? Korisnik { get; set; }
    public List<NarudzbaStavkaDTO> Stavke { get; set; } = new();
}

public class NarudzbaStavkaDTO
{
    public int Id { get; set; }
    public int TipKarteId { get; set; }
    public int Kolicina { get; set; }
    public decimal CijenaPoKomadu { get; set; }
    public decimal Ukupno { get; set; }
    public TipKarteDTO? TipKarte { get; set; }
    public List<KartaDTO> Karte { get; set; } = new();
}

public class TipKarteDTO
{
    public int Id { get; set; }
    public int DogadjajId { get; set; }
    public string Naziv { get; set; } = null!;
    public string? Opis { get; set; }
    public decimal Cijena { get; set; }
    public int UkupnoKarata { get; set; }
    public int ProdanoKarata { get; set; }
    public int DostupnoKarata => UkupnoKarata - ProdanoKarata;
    public string? Boja { get; set; }
    public DogadjajDTO? Dogadjaj { get; set; }
}

public class KartaDTO
{
    public int Id { get; set; }
    public int NarudzbaStavkaId { get; set; }
    public string QRKod { get; set; } = null!;
    public bool IsKoristena { get; set; }
    public DateTime? DatumKoristenja { get; set; }
}
