using System.Globalization;
using GdjeIdes.Model.DTOs.Reports;
using GdjeIdes.Model.Exceptions;
using GdjeIdes.Service.Database;
using GdjeIdes.Service.Interfaces;
using Microsoft.EntityFrameworkCore;
using QuestPDF.Fluent;
using QuestPDF.Helpers;
using QuestPDF.Infrastructure;

namespace GdjeIdes.Service.Services;

public class PdfReportService : IPdfReportService
{
    private readonly GdjeIdesContext _context;
    private readonly IQRCodeService _qrService;
    private static readonly CultureInfo Bs = CultureInfo.GetCultureInfo("bs-Latn-BA");

    static PdfReportService()
    {
        QuestPDF.Settings.License = LicenseType.Community;
    }

    public PdfReportService(GdjeIdesContext context, IQRCodeService qrService)
    {
        _context = context;
        _qrService = qrService;
    }

    public byte[] GenerateProdajaPdf(ProdajaReportDTO r)
    {
        return Document.Create(doc =>
        {
            doc.Page(p =>
            {
                p.Margin(30);
                p.Size(PageSizes.A4);
                p.DefaultTextStyle(t => t.FontSize(10));
                p.Header().Column(c =>
                {
                    c.Item().Text("Izvještaj prodaje").FontSize(18).Bold();
                    c.Item().Text($"Period: {r.DatumOd:dd.MM.yyyy} - {r.DatumDo:dd.MM.yyyy}");
                    c.Item().Text($"Generirano: {DateTime.UtcNow:dd.MM.yyyy HH:mm}");
                });

                p.Content().PaddingVertical(10).Column(c =>
                {
                    c.Spacing(10);

                    c.Item().Row(r2 =>
                    {
                        r2.RelativeItem().Background(Colors.Grey.Lighten3).Padding(8).Column(x =>
                        {
                            x.Item().Text("Ukupno narudžbi").Bold();
                            x.Item().Text(r.UkupnoNarudzbi.ToString()).FontSize(14);
                        });
                        r2.RelativeItem().Background(Colors.Grey.Lighten3).Padding(8).Column(x =>
                        {
                            x.Item().Text("Ukupno karata").Bold();
                            x.Item().Text(r.UkupnoKarata.ToString()).FontSize(14);
                        });
                        r2.RelativeItem().Background(Colors.Grey.Lighten3).Padding(8).Column(x =>
                        {
                            x.Item().Text("Ukupan prihod").Bold();
                            x.Item().Text($"{r.UkupanPrihod.ToString("N2", Bs)} KM").FontSize(14);
                        });
                        r2.RelativeItem().Background(Colors.Grey.Lighten3).Padding(8).Column(x =>
                        {
                            x.Item().Text("Prosječna narudžba").Bold();
                            x.Item().Text($"{r.ProsjecnaNarudzba.ToString("N2", Bs)} KM").FontSize(14);
                        });
                    });

                    c.Item().Text("Top 10 događaja").Bold().FontSize(13);
                    c.Item().Table(t =>
                    {
                        t.ColumnsDefinition(cd =>
                        {
                            cd.RelativeColumn(4);
                            cd.RelativeColumn();
                            cd.RelativeColumn();
                            cd.RelativeColumn();
                        });
                        t.Header(h =>
                        {
                            h.Cell().Element(Hd).Text("Događaj");
                            h.Cell().Element(Hd).AlignRight().Text("Prodano");
                            h.Cell().Element(Hd).AlignRight().Text("Prihod (KM)");
                            h.Cell().Element(Hd).AlignRight().Text("Ocjena");
                        });
                        foreach (var d in r.TopDogadjaji)
                        {
                            t.Cell().Element(Cd).Text(d.Naziv);
                            t.Cell().Element(Cd).AlignRight().Text(d.BrojProdanih.ToString());
                            t.Cell().Element(Cd).AlignRight().Text(d.Prihod.ToString("N2", Bs));
                            t.Cell().Element(Cd).AlignRight().Text(d.Ocjena.ToString("0.00"));
                        }
                    });

                    c.Item().Text("Prodaja po danu").Bold().FontSize(13);
                    c.Item().Table(t =>
                    {
                        t.ColumnsDefinition(cd =>
                        {
                            cd.RelativeColumn(2);
                            cd.RelativeColumn();
                            cd.RelativeColumn();
                        });
                        t.Header(h =>
                        {
                            h.Cell().Element(Hd).Text("Datum");
                            h.Cell().Element(Hd).AlignRight().Text("Narudžbi");
                            h.Cell().Element(Hd).AlignRight().Text("Prihod (KM)");
                        });
                        foreach (var d in r.PoDanu)
                        {
                            t.Cell().Element(Cd).Text(d.Datum.ToString("dd.MM.yyyy"));
                            t.Cell().Element(Cd).AlignRight().Text(d.BrojNarudzbi.ToString());
                            t.Cell().Element(Cd).AlignRight().Text(d.Prihod.ToString("N2", Bs));
                        }
                    });
                });

                p.Footer().AlignCenter().Text(x =>
                {
                    x.Span("Stranica ");
                    x.CurrentPageNumber();
                    x.Span(" od ");
                    x.TotalPages();
                });
            });
        }).GeneratePdf();
    }

    public byte[] GenerateDashboardPdf(DashboardDTO d)
    {
        return Document.Create(doc =>
        {
            doc.Page(p =>
            {
                p.Margin(30);
                p.Size(PageSizes.A4);
                p.DefaultTextStyle(t => t.FontSize(10));
                p.Header().Column(c =>
                {
                    c.Item().Text("Dashboard - GdjeIdes").FontSize(18).Bold();
                    c.Item().Text($"Generirano: {DateTime.UtcNow:dd.MM.yyyy HH:mm}");
                });
                p.Content().PaddingVertical(10).Column(c =>
                {
                    c.Spacing(10);
                    c.Item().Row(r =>
                    {
                        r.RelativeItem().Background(Colors.Blue.Lighten4).Padding(8).Column(x =>
                        {
                            x.Item().Text("Korisnika").Bold();
                            x.Item().Text(d.UkupnoKorisnika.ToString()).FontSize(14);
                        });
                        r.RelativeItem().Background(Colors.Blue.Lighten4).Padding(8).Column(x =>
                        {
                            x.Item().Text("Događaja (aktivnih)").Bold();
                            x.Item().Text($"{d.AktivnihDogadjaja} / {d.UkupnoDogadjaja}").FontSize(14);
                        });
                        r.RelativeItem().Background(Colors.Blue.Lighten4).Padding(8).Column(x =>
                        {
                            x.Item().Text("Prodanih karata").Bold();
                            x.Item().Text(d.UkupnoProdanihKarata.ToString()).FontSize(14);
                        });
                        r.RelativeItem().Background(Colors.Blue.Lighten4).Padding(8).Column(x =>
                        {
                            x.Item().Text("Ukupan prihod").Bold();
                            x.Item().Text($"{d.UkupanPrihod.ToString("N2", Bs)} KM").FontSize(14);
                        });
                    });

                    c.Item().Text($"Prihod ovaj mjesec: {d.PrihodOvajMjesec.ToString("N2", Bs)} KM ({d.NarudzbiOvajMjesec} narudžbi)").Italic();
                    c.Item().Text($"Novih korisnika ovaj mjesec: {d.NovihKorisnikaOvajMjesec}").Italic();

                    c.Item().Text("Top događaji").Bold().FontSize(13);
                    c.Item().Table(t =>
                    {
                        t.ColumnsDefinition(cd =>
                        {
                            cd.RelativeColumn(4);
                            cd.RelativeColumn();
                            cd.RelativeColumn();
                        });
                        t.Header(h =>
                        {
                            h.Cell().Element(Hd).Text("Naziv");
                            h.Cell().Element(Hd).AlignRight().Text("Prodano");
                            h.Cell().Element(Hd).AlignRight().Text("Prihod");
                        });
                        foreach (var top in d.TopDogadjaji)
                        {
                            t.Cell().Element(Cd).Text(top.Naziv);
                            t.Cell().Element(Cd).AlignRight().Text(top.BrojProdanih.ToString());
                            t.Cell().Element(Cd).AlignRight().Text(top.Prihod.ToString("N2", Bs));
                        }
                    });

                    c.Item().Text("Prodaja po kategoriji").Bold().FontSize(13);
                    c.Item().Table(t =>
                    {
                        t.ColumnsDefinition(cd =>
                        {
                            cd.RelativeColumn(3);
                            cd.RelativeColumn();
                            cd.RelativeColumn();
                            cd.RelativeColumn();
                        });
                        t.Header(h =>
                        {
                            h.Cell().Element(Hd).Text("Kategorija");
                            h.Cell().Element(Hd).AlignRight().Text("Događaja");
                            h.Cell().Element(Hd).AlignRight().Text("Prodano");
                            h.Cell().Element(Hd).AlignRight().Text("Prihod");
                        });
                        foreach (var k in d.ProdajaPoKategoriji)
                        {
                            t.Cell().Element(Cd).Text(k.Naziv);
                            t.Cell().Element(Cd).AlignRight().Text(k.BrojDogadjaja.ToString());
                            t.Cell().Element(Cd).AlignRight().Text(k.BrojProdanih.ToString());
                            t.Cell().Element(Cd).AlignRight().Text(k.Prihod.ToString("N2", Bs));
                        }
                    });
                });
                p.Footer().AlignCenter().Text(x =>
                {
                    x.Span("Stranica ");
                    x.CurrentPageNumber();
                    x.Span(" od ");
                    x.TotalPages();
                });
            });
        }).GeneratePdf();
    }

    public byte[] GenerateKartaPdf(int kartaId)
    {
        var karta = _context.Karte
            .Include(k => k.NarudzbaStavka).ThenInclude(s => s.Narudzba).ThenInclude(n => n.Korisnik)
            .Include(k => k.NarudzbaStavka).ThenInclude(s => s.TipKarte).ThenInclude(t => t.Dogadjaj).ThenInclude(d => d.Mjesto)
            .FirstOrDefault(k => k.Id == kartaId)
            ?? throw new UserException("Karta nije pronađena");

        var dogadjaj = karta.NarudzbaStavka.TipKarte.Dogadjaj;
        var qrPng = _qrService.GenerirajSliku(karta.QRKod);

        return Document.Create(doc =>
        {
            doc.Page(p =>
            {
                p.Margin(30);
                p.Size(PageSizes.A4);
                p.DefaultTextStyle(t => t.FontSize(11));

                p.Header().Background(Colors.Black).Padding(15).Row(r =>
                {
                    r.RelativeItem().Text("GDJE IDEŠ - ULAZNICA").FontColor(Colors.White).FontSize(18).Bold();
                    r.ConstantItem(100).Text($"#{karta.NarudzbaStavka.Narudzba.BrojNarudzbe}").FontColor(Colors.White).AlignRight();
                });

                p.Content().PaddingVertical(15).Column(c =>
                {
                    c.Spacing(8);
                    c.Item().Text(dogadjaj.Naziv).FontSize(22).Bold();
                    c.Item().Text($"{dogadjaj.Datum:dddd, dd.MM.yyyy} u {dogadjaj.Vrijeme:hh\\:mm}");
                    c.Item().Text($"Mjesto: {dogadjaj.Mjesto?.Naziv}, {dogadjaj.Mjesto?.Adresa}, {dogadjaj.Mjesto?.Grad}");
                    c.Item().LineHorizontal(0.5f);
                    c.Item().Row(r =>
                    {
                        r.RelativeItem().Column(x =>
                        {
                            x.Item().Text("Tip karte").Bold();
                            x.Item().Text(karta.NarudzbaStavka.TipKarte.Naziv);
                            x.Item().PaddingTop(10).Text("Vlasnik").Bold();
                            x.Item().Text($"{karta.NarudzbaStavka.Narudzba.Korisnik.Ime} {karta.NarudzbaStavka.Narudzba.Korisnik.Prezime}");
                            x.Item().PaddingTop(10).Text("Cijena").Bold();
                            x.Item().Text($"{karta.NarudzbaStavka.CijenaPoKomadu.ToString("N2", Bs)} KM");
                            x.Item().PaddingTop(10).Text("Kod karte").Bold();
                            x.Item().Text(karta.QRKod).FontFamily("Courier New");
                        });
                        r.ConstantItem(180).Image(qrPng).FitArea();
                    });
                    c.Item().PaddingTop(20).Background(Colors.Yellow.Lighten4).Padding(10).Text(
                        "Skenirajte QR kod na ulazu. Karta vrijedi samo za jednokratan ulaz na navedeni događaj."
                    );
                });
            });
        }).GeneratePdf();
    }

    private static IContainer Hd(IContainer c) => c.Background(Colors.Grey.Lighten2).Padding(5).DefaultTextStyle(t => t.Bold());
    private static IContainer Cd(IContainer c) => c.BorderBottom(0.5f).BorderColor(Colors.Grey.Lighten1).Padding(5);
}
