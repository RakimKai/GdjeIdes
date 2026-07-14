using GdjeIdes.Model.DTOs.Reports;
using GdjeIdes.Model.SearchObjects;
using GdjeIdes.Service.Database;
using GdjeIdes.Service.Interfaces;
using Microsoft.EntityFrameworkCore;

namespace GdjeIdes.Service.Services;

public class ReportsService : IReportsService
{
    private readonly GdjeIdesContext _context;

    public ReportsService(GdjeIdesContext context)
    {
        _context = context;
    }

    public async Task<DashboardDTO> GetDashboardAsync()
    {
        var sad = DateTime.UtcNow;
        var pocetakMjeseca = new DateTime(sad.Year, sad.Month, 1);
        var prije30 = sad.Date.AddDays(-30);

        var ukupnoKorisnika = await _context.Korisnici.CountAsync();
        var ukupnoDogadjaja = await _context.Dogadjaji.CountAsync();
        var aktivnih = await _context.Dogadjaji.CountAsync(d => d.Status == "Aktivan" && d.Datum >= sad.Date);

        var placene = _context.Narudzbe.Where(n => n.Status == "Paid");
        var ukupnoKarata = await _context.Karte.CountAsync(k => k.NarudzbaStavka.Narudzba.Status == "Paid");
        var ukupanPrihod = await placene.SumAsync(n => (decimal?)n.UkupanIznos) ?? 0m;
        var prihodMjesec = await placene.Where(n => n.DatumNarudzbe >= pocetakMjeseca).SumAsync(n => (decimal?)n.UkupanIznos) ?? 0m;
        var narudzbiMjesec = await placene.CountAsync(n => n.DatumNarudzbe >= pocetakMjeseca);
        var novihKorisnikaMjesec = await _context.Korisnici.CountAsync(k => k.DatumRegistracije >= pocetakMjeseca);

        var topRaw = await _context.NarudzbeStavke
            .Where(s => s.Narudzba.Status == "Paid")
            .GroupBy(s => new { s.TipKarte.DogadjajId, s.TipKarte.Dogadjaj.Naziv, s.TipKarte.Dogadjaj.ProsjecnaOcjena })
            .Select(g => new TopDogadjajDTO
            {
                Id = g.Key.DogadjajId,
                Naziv = g.Key.Naziv,
                BrojProdanih = g.Sum(s => s.Kolicina),
                Prihod = g.Sum(s => s.Ukupno),
                Ocjena = g.Key.ProsjecnaOcjena
            })
            .OrderByDescending(t => t.BrojProdanih)
            .Take(5)
            .ToListAsync();

        var prodajaPoDanu = await placene
            .Where(n => n.DatumNarudzbe >= prije30)
            .GroupBy(n => n.DatumNarudzbe.Date)
            .Select(g => new ProdajaPoDanuDTO
            {
                Datum = g.Key,
                BrojNarudzbi = g.Count(),
                Prihod = g.Sum(n => n.UkupanIznos)
            })
            .OrderBy(x => x.Datum)
            .ToListAsync();

        var kategorije = await _context.DogadjajiKategorije
            .Select(dk => new
            {
                dk.KategorijaId,
                Naziv = dk.Kategorija.Naziv,
                Prodano = dk.Dogadjaj.TipoviKarata.Sum(t => t.ProdanoKarata),
                Prihod = dk.Dogadjaj.TipoviKarata.Sum(t => (decimal?)(t.Cijena * t.ProdanoKarata)) ?? 0m,
                DogadjajId = dk.DogadjajId
            })
            .ToListAsync();

        var kategorijeStat = kategorije
            .GroupBy(x => new { x.KategorijaId, x.Naziv })
            .Select(g => new KategorijaStatDTO
            {
                KategorijaId = g.Key.KategorijaId,
                Naziv = g.Key.Naziv,
                BrojDogadjaja = g.Select(x => x.DogadjajId).Distinct().Count(),
                BrojProdanih = g.Sum(x => x.Prodano),
                Prihod = g.Sum(x => x.Prihod)
            })
            .OrderByDescending(k => k.Prihod)
            .ToList();

        // ProdanoOvajMjesec: karte gdje je narudžba Paid i pripadaju tekućem mjesecu (po datumu narudžbe)
        var prodanoOvajMjesec = await _context.Karte.CountAsync(k =>
            k.NarudzbaStavka.Narudzba.Status == "Paid"
            && k.NarudzbaStavka.Narudzba.DatumNarudzbe >= pocetakMjeseca);

        // Top 5 događaja po broju prodatih karata za tekuću sedmicu (pon-ned)
        var danas = sad.Date;
        int diff = ((int)danas.DayOfWeek + 6) % 7; // pon = 0
        var pocetakSedmice = danas.AddDays(-diff);
        var krajSedmice = pocetakSedmice.AddDays(7);
        var top5OveSedmice = await _context.NarudzbeStavke
            .Where(s => s.Narudzba.Status == "Paid"
                       && s.Narudzba.DatumNarudzbe >= pocetakSedmice
                       && s.Narudzba.DatumNarudzbe < krajSedmice)
            .GroupBy(s => new { s.TipKarte.DogadjajId, s.TipKarte.Dogadjaj.Naziv, s.TipKarte.Dogadjaj.ProsjecnaOcjena })
            .Select(g => new TopDogadjajDTO
            {
                Id = g.Key.DogadjajId,
                Naziv = g.Key.Naziv,
                BrojProdanih = g.Sum(s => s.Kolicina),
                Prihod = g.Sum(s => s.Ukupno),
                Ocjena = g.Key.ProsjecnaOcjena
            })
            .OrderByDescending(t => t.BrojProdanih)
            .Take(5)
            .ToListAsync();

        // Skorije aktivnosti - posljednjih 10
        var noveNarudzbe = await _context.Narudzbe
            .OrderByDescending(n => n.DatumNarudzbe)
            .Take(10)
            .Select(n => new AktivnostDTO { Tip = "Narudzba", Opis = "Nova narudžba " + n.BrojNarudzbe, Vrijeme = n.DatumNarudzbe, EntitetId = n.Id })
            .ToListAsync();
        var novePrijave = await _context.Prijave
            .OrderByDescending(p => p.DatumPrijave)
            .Take(10)
            .Select(p => new AktivnostDTO { Tip = "Prijava", Opis = "Nova prijava recenzije", Vrijeme = p.DatumPrijave, EntitetId = p.Id })
            .ToListAsync();
        var noveRecenzije = await _context.Recenzije
            .OrderByDescending(r => r.DatumKreiranja)
            .Take(10)
            .Select(r => new AktivnostDTO { Tip = "Recenzija", Opis = "Nova recenzija (" + r.Ocjena + "*)", Vrijeme = r.DatumKreiranja, EntitetId = r.Id })
            .ToListAsync();
        var noviKorisnici = await _context.Korisnici
            .OrderByDescending(k => k.DatumRegistracije)
            .Take(10)
            .Select(k => new AktivnostDTO { Tip = "Korisnik", Opis = "Novi korisnik " + k.KorisnickoIme, Vrijeme = k.DatumRegistracije, EntitetId = k.Id })
            .ToListAsync();
        var skorijeAktivnosti = noveNarudzbe.Concat(novePrijave).Concat(noveRecenzije).Concat(noviKorisnici)
            .OrderByDescending(a => a.Vrijeme)
            .Take(10)
            .ToList();

        // Prodaja zadnjih 6 mjeseci (uključujući tekući)
        var pocetak6 = new DateTime(sad.Year, sad.Month, 1).AddMonths(-5);
        var raw6 = await placene
            .Where(n => n.DatumNarudzbe >= pocetak6)
            .Select(n => new { n.DatumNarudzbe.Year, n.DatumNarudzbe.Month, n.UkupanIznos })
            .ToListAsync();
        var grouped6 = raw6
            .GroupBy(x => new { x.Year, x.Month })
            .ToDictionary(g => new DateTime(g.Key.Year, g.Key.Month, 1), g => g.Sum(x => x.UkupanIznos));
        var prodaja6 = new List<MjesecPrihodDTO>();
        for (int i = 0; i < 6; i++)
        {
            var m = pocetak6.AddMonths(i);
            prodaja6.Add(new MjesecPrihodDTO
            {
                Mjesec = m.ToString("yyyy-MM"),
                Prihod = grouped6.TryGetValue(m, out var v) ? v : 0m
            });
        }

        return new DashboardDTO
        {
            UkupnoKorisnika = ukupnoKorisnika,
            UkupnoDogadjaja = ukupnoDogadjaja,
            AktivnihDogadjaja = aktivnih,
            UkupnoProdanihKarata = ukupnoKarata,
            UkupanPrihod = ukupanPrihod,
            PrihodOvajMjesec = prihodMjesec,
            NarudzbiOvajMjesec = narudzbiMjesec,
            NovihKorisnikaOvajMjesec = novihKorisnikaMjesec,
            TopDogadjaji = topRaw,
            ProdajaZadnjih30Dana = prodajaPoDanu,
            ProdajaPoKategoriji = kategorijeStat,
            ProdanoOvajMjesec = prodanoOvajMjesec,
            Top5OveSedmice = top5OveSedmice,
            SkorijeAktivnosti = skorijeAktivnosti,
            ProdajaZadnjih6Mjeseci = prodaja6
        };
    }

    private async Task<List<MjesecPrihodDTO>> GetMjesecniPrihodAsync(int godina)
    {
        var pocetak = new DateTime(godina, 1, 1);
        var kraj = new DateTime(godina + 1, 1, 1);
        var raw = await _context.Narudzbe
            .Where(n => n.Status == "Paid" && n.DatumNarudzbe >= pocetak && n.DatumNarudzbe < kraj)
            .Select(n => new { n.DatumNarudzbe.Month, n.UkupanIznos })
            .ToListAsync();
        var grouped = raw.GroupBy(x => x.Month).ToDictionary(g => g.Key, g => g.Sum(x => x.UkupanIznos));
        var lista = new List<MjesecPrihodDTO>();
        for (int m = 1; m <= 12; m++)
        {
            lista.Add(new MjesecPrihodDTO
            {
                Mjesec = $"{godina:0000}-{m:00}",
                Prihod = grouped.TryGetValue(m, out var v) ? v : 0m
            });
        }
        return lista;
    }

    public async Task<ProdajaReportDTO> GetProdajaAsync(ReportPeriodSearchObject period)
    {
        var od = period.DatumOd ?? DateTime.UtcNow.Date.AddDays(-30);
        var doD = period.DatumDo ?? DateTime.UtcNow;

        var narudzbe = _context.Narudzbe
            .Where(n => n.Status == "Paid" && n.DatumNarudzbe >= od && n.DatumNarudzbe <= doD);

        var ukupnoNarudzbi = await narudzbe.CountAsync();
        var ukupanPrihod = await narudzbe.SumAsync(n => (decimal?)n.UkupanIznos) ?? 0m;
        var ukupnoKarata = await _context.Karte.CountAsync(k =>
            k.NarudzbaStavka.Narudzba.Status == "Paid"
            && k.NarudzbaStavka.Narudzba.DatumNarudzbe >= od
            && k.NarudzbaStavka.Narudzba.DatumNarudzbe <= doD);

        var poDanu = await narudzbe
            .GroupBy(n => n.DatumNarudzbe.Date)
            .Select(g => new ProdajaPoDanuDTO
            {
                Datum = g.Key,
                BrojNarudzbi = g.Count(),
                Prihod = g.Sum(n => n.UkupanIznos)
            })
            .OrderBy(x => x.Datum)
            .ToListAsync();

        var top = await _context.NarudzbeStavke
            .Where(s => s.Narudzba.Status == "Paid"
                       && s.Narudzba.DatumNarudzbe >= od
                       && s.Narudzba.DatumNarudzbe <= doD)
            .GroupBy(s => new { s.TipKarte.DogadjajId, s.TipKarte.Dogadjaj.Naziv, s.TipKarte.Dogadjaj.ProsjecnaOcjena })
            .Select(g => new TopDogadjajDTO
            {
                Id = g.Key.DogadjajId,
                Naziv = g.Key.Naziv,
                BrojProdanih = g.Sum(s => s.Kolicina),
                Prihod = g.Sum(s => s.Ukupno),
                Ocjena = g.Key.ProsjecnaOcjena
            })
            .OrderByDescending(t => t.Prihod)
            .Take(10)
            .ToListAsync();

        var tekucaGodina = DateTime.UtcNow.Year;
        var poMjesecima = await GetMjesecniPrihodAsync(tekucaGodina);
        var poMjesecimaPrethodna = await GetMjesecniPrihodAsync(tekucaGodina - 1);

        return new ProdajaReportDTO
        {
            DatumOd = od,
            DatumDo = doD,
            UkupnoNarudzbi = ukupnoNarudzbi,
            UkupnoKarata = ukupnoKarata,
            UkupanPrihod = ukupanPrihod,
            ProsjecnaNarudzba = ukupnoNarudzbi > 0 ? Math.Round(ukupanPrihod / ukupnoNarudzbi, 2) : 0,
            PoDanu = poDanu,
            TopDogadjaji = top,
            PoMjesecima = poMjesecima,
            PoMjesecimaPrethodnaGodina = poMjesecimaPrethodna
        };
    }

    public async Task<KorisniciReportDTO> GetKorisniciAsync()
    {
        var svi = _context.Korisnici.IgnoreQueryFilters();
        var ukupno = await svi.CountAsync();
        var premium = await svi.CountAsync(k => k.IsPremium && !k.IsDeleted);
        var obrisani = await svi.CountAsync(k => k.IsDeleted);

        var lokacije = await _context.Korisnici
            .Where(k => k.Lokacija != null)
            .GroupBy(k => k.Lokacija!)
            .Select(g => new LokacijaStatDTO { Lokacija = g.Key, BrojKorisnika = g.Count() })
            .OrderByDescending(x => x.BrojKorisnika)
            .Take(10)
            .ToListAsync();

        var poMjesecu = await _context.Korisnici
            .GroupBy(k => new { k.DatumRegistracije.Year, k.DatumRegistracije.Month })
            .Select(g => new MjesecStatDTO { Godina = g.Key.Year, Mjesec = g.Key.Month, Broj = g.Count() })
            .OrderBy(x => x.Godina).ThenBy(x => x.Mjesec)
            .ToListAsync();

        return new KorisniciReportDTO
        {
            UkupnoKorisnika = ukupno,
            Premium = premium,
            Obrisani = obrisani,
            PoLokaciji = lokacije,
            RegistracijePoMjesecu = poMjesecu
        };
    }

    public async Task<DogadjajiReportDTO> GetDogadjajiAsync()
    {
        var ukupno = await _context.Dogadjaji.CountAsync();
        var aktivnih = await _context.Dogadjaji.CountAsync(d => d.Status == "Aktivan");
        var zavrsenih = await _context.Dogadjaji.CountAsync(d => d.Status == "Završen" || d.Datum < DateTime.UtcNow.Date);

        var najprodavaniji = await _context.NarudzbeStavke
            .Where(s => s.Narudzba.Status == "Paid")
            .GroupBy(s => new { s.TipKarte.DogadjajId, s.TipKarte.Dogadjaj.Naziv, s.TipKarte.Dogadjaj.ProsjecnaOcjena })
            .Select(g => new TopDogadjajDTO
            {
                Id = g.Key.DogadjajId,
                Naziv = g.Key.Naziv,
                BrojProdanih = g.Sum(s => s.Kolicina),
                Prihod = g.Sum(s => s.Ukupno),
                Ocjena = g.Key.ProsjecnaOcjena
            })
            .OrderByDescending(t => t.BrojProdanih)
            .Take(10)
            .ToListAsync();

        var kategorije = await _context.DogadjajiKategorije
            .Select(dk => new
            {
                dk.KategorijaId,
                Naziv = dk.Kategorija.Naziv,
                Prodano = dk.Dogadjaj.TipoviKarata.Sum(t => t.ProdanoKarata),
                Prihod = dk.Dogadjaj.TipoviKarata.Sum(t => (decimal?)(t.Cijena * t.ProdanoKarata)) ?? 0m,
                DogadjajId = dk.DogadjajId
            })
            .ToListAsync();

        var stat = kategorije
            .GroupBy(x => new { x.KategorijaId, x.Naziv })
            .Select(g => new KategorijaStatDTO
            {
                KategorijaId = g.Key.KategorijaId,
                Naziv = g.Key.Naziv,
                BrojDogadjaja = g.Select(x => x.DogadjajId).Distinct().Count(),
                BrojProdanih = g.Sum(x => x.Prodano),
                Prihod = g.Sum(x => x.Prihod)
            })
            .OrderByDescending(k => k.Prihod)
            .ToList();

        return new DogadjajiReportDTO
        {
            UkupnoDogadjaja = ukupno,
            Aktivnih = aktivnih,
            Zavrsenih = zavrsenih,
            NajprodavanijiDogadjaji = najprodavaniji,
            PoKategoriji = stat
        };
    }
}
