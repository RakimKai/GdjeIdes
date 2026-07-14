using System.Globalization;
using System.Text;
using GdjeIdes.Model.DTOs.Reports;
using GdjeIdes.Service.Interfaces;

namespace GdjeIdes.Service.Services;

public class CsvReportService : ICsvReportService
{
    private static readonly CultureInfo Inv = CultureInfo.InvariantCulture;

    public byte[] ExportProdaja(ProdajaReportDTO r)
    {
        var sb = new StringBuilder();
        sb.AppendLine($"Period;{r.DatumOd:yyyy-MM-dd};{r.DatumDo:yyyy-MM-dd}");
        sb.AppendLine($"Ukupno narudžbi;{r.UkupnoNarudzbi}");
        sb.AppendLine($"Ukupno karata;{r.UkupnoKarata}");
        sb.AppendLine($"Ukupan prihod;{r.UkupanPrihod.ToString(Inv)}");
        sb.AppendLine($"Prosječna narudžba;{r.ProsjecnaNarudzba.ToString(Inv)}");
        sb.AppendLine();
        sb.AppendLine("Datum;Narudzbi;Prihod");
        foreach (var d in r.PoDanu)
            sb.AppendLine($"{d.Datum:yyyy-MM-dd};{d.BrojNarudzbi};{d.Prihod.ToString(Inv)}");
        sb.AppendLine();
        sb.AppendLine("Top dogadjaji;Prodano;Prihod;Ocjena");
        foreach (var d in r.TopDogadjaji)
            sb.AppendLine($"{Escape(d.Naziv)};{d.BrojProdanih};{d.Prihod.ToString(Inv)};{d.Ocjena.ToString(Inv)}");
        return WithBom(sb);
    }

    public byte[] ExportKorisnici(KorisniciReportDTO r)
    {
        var sb = new StringBuilder();
        sb.AppendLine($"Ukupno;{r.UkupnoKorisnika}");
        sb.AppendLine($"Premium;{r.Premium}");
        sb.AppendLine($"Obrisani;{r.Obrisani}");
        sb.AppendLine();
        sb.AppendLine("Lokacija;Broj");
        foreach (var l in r.PoLokaciji)
            sb.AppendLine($"{Escape(l.Lokacija)};{l.BrojKorisnika}");
        sb.AppendLine();
        sb.AppendLine("Godina;Mjesec;Registracija");
        foreach (var m in r.RegistracijePoMjesecu)
            sb.AppendLine($"{m.Godina};{m.Mjesec};{m.Broj}");
        return WithBom(sb);
    }

    public byte[] ExportDogadjaji(DogadjajiReportDTO r)
    {
        var sb = new StringBuilder();
        sb.AppendLine($"Ukupno;{r.UkupnoDogadjaja}");
        sb.AppendLine($"Aktivnih;{r.Aktivnih}");
        sb.AppendLine($"Završenih;{r.Zavrsenih}");
        sb.AppendLine();
        sb.AppendLine("Dogadjaj;Prodano;Prihod;Ocjena");
        foreach (var d in r.NajprodavanijiDogadjaji)
            sb.AppendLine($"{Escape(d.Naziv)};{d.BrojProdanih};{d.Prihod.ToString(Inv)};{d.Ocjena.ToString(Inv)}");
        sb.AppendLine();
        sb.AppendLine("Kategorija;Dogadjaja;Prodano;Prihod");
        foreach (var k in r.PoKategoriji)
            sb.AppendLine($"{Escape(k.Naziv)};{k.BrojDogadjaja};{k.BrojProdanih};{k.Prihod.ToString(Inv)}");
        return WithBom(sb);
    }

    private static string Escape(string s) => s.Contains(';') || s.Contains('"') ? $"\"{s.Replace("\"", "\"\"")}\"" : s;

    private static byte[] WithBom(StringBuilder sb)
    {
        var preamble = Encoding.UTF8.GetPreamble();
        var body = Encoding.UTF8.GetBytes(sb.ToString());
        var result = new byte[preamble.Length + body.Length];
        Buffer.BlockCopy(preamble, 0, result, 0, preamble.Length);
        Buffer.BlockCopy(body, 0, result, preamble.Length, body.Length);
        return result;
    }
}
