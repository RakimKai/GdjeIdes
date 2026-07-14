namespace GdjeIdes.Model.DTOs.Reports;

public class DashboardDTO
{
    public int UkupnoKorisnika { get; set; }
    public int UkupnoDogadjaja { get; set; }
    public int AktivnihDogadjaja { get; set; }
    public int UkupnoProdanihKarata { get; set; }
    public decimal UkupanPrihod { get; set; }
    public decimal PrihodOvajMjesec { get; set; }
    public int NarudzbiOvajMjesec { get; set; }
    public int NovihKorisnikaOvajMjesec { get; set; }
    public List<TopDogadjajDTO> TopDogadjaji { get; set; } = new();
    public List<ProdajaPoDanuDTO> ProdajaZadnjih30Dana { get; set; } = new();
    public List<KategorijaStatDTO> ProdajaPoKategoriji { get; set; } = new();
    public int ProdanoOvajMjesec { get; set; }
    public List<TopDogadjajDTO> Top5OveSedmice { get; set; } = new();
    public List<AktivnostDTO> SkorijeAktivnosti { get; set; } = new();
    public List<MjesecPrihodDTO> ProdajaZadnjih6Mjeseci { get; set; } = new();
}

public class AktivnostDTO
{
    public string Tip { get; set; } = null!;
    public string Opis { get; set; } = null!;
    public DateTime Vrijeme { get; set; }
    public int EntitetId { get; set; }
}

public class MjesecPrihodDTO
{
    public string Mjesec { get; set; } = null!; // "yyyy-MM"
    public decimal Prihod { get; set; }
}

public class TopDogadjajDTO
{
    public int Id { get; set; }
    public string Naziv { get; set; } = null!;
    public int BrojProdanih { get; set; }
    public decimal Prihod { get; set; }
    public decimal Ocjena { get; set; }
}

public class ProdajaPoDanuDTO
{
    public DateTime Datum { get; set; }
    public int BrojNarudzbi { get; set; }
    public decimal Prihod { get; set; }
}

public class KategorijaStatDTO
{
    public int KategorijaId { get; set; }
    public string Naziv { get; set; } = null!;
    public int BrojDogadjaja { get; set; }
    public int BrojProdanih { get; set; }
    public decimal Prihod { get; set; }
}

public class ProdajaReportDTO
{
    public DateTime DatumOd { get; set; }
    public DateTime DatumDo { get; set; }
    public int UkupnoNarudzbi { get; set; }
    public int UkupnoKarata { get; set; }
    public decimal UkupanPrihod { get; set; }
    public decimal ProsjecnaNarudzba { get; set; }
    public List<ProdajaPoDanuDTO> PoDanu { get; set; } = new();
    public List<TopDogadjajDTO> TopDogadjaji { get; set; } = new();
    public List<MjesecPrihodDTO> PoMjesecima { get; set; } = new();
    public List<MjesecPrihodDTO> PoMjesecimaPrethodnaGodina { get; set; } = new();
}

public class KorisniciReportDTO
{
    public int UkupnoKorisnika { get; set; }
    public int Premium { get; set; }
    public int Obrisani { get; set; }
    public List<LokacijaStatDTO> PoLokaciji { get; set; } = new();
    public List<MjesecStatDTO> RegistracijePoMjesecu { get; set; } = new();
}

public class LokacijaStatDTO
{
    public string Lokacija { get; set; } = null!;
    public int BrojKorisnika { get; set; }
}

public class MjesecStatDTO
{
    public int Godina { get; set; }
    public int Mjesec { get; set; }
    public int Broj { get; set; }
}

public class DogadjajiReportDTO
{
    public int UkupnoDogadjaja { get; set; }
    public int Aktivnih { get; set; }
    public int Zavrsenih { get; set; }
    public List<TopDogadjajDTO> NajprodavanijiDogadjaji { get; set; } = new();
    public List<KategorijaStatDTO> PoKategoriji { get; set; } = new();
}
