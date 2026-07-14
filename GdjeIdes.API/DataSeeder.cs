using GdjeIdes.Model.Models;
using GdjeIdes.Service.Database;
using Microsoft.EntityFrameworkCore;

namespace GdjeIdes.API;

public static class DataSeeder
{
    public static async Task SeedAsync(GdjeIdesContext ctx, IServiceProvider sp, ILogger logger)
    {
        try
        {
            // Uvijek osiguraj ispravne test kredencijale (desktop/mobile/organizator = "test")
            const string testSalt = "dGVzdHNhbHQxMjM0NTY=";
            const string testHash = "TASznTxMTE6UNpd4OVieVImzigTOWR1uYSTR+FRTsFo=";
            var testUsers = await ctx.Korisnici.Where(k => new[] { "desktop", "mobile", "organizator" }.Contains(k.KorisnickoIme)).ToListAsync();
            foreach (var u in testUsers)
            {
                if (u.LozinkaSalt != testSalt || u.LozinkaHash != testHash)
                {
                    u.LozinkaSalt = testSalt;
                    u.LozinkaHash = testHash;
                }
            }
            // Uskladi kategoriju "Koncerti" (iz stare migracije) sa "Muzika"
            var katMuzika = await ctx.Kategorije.FirstOrDefaultAsync(k => k.Id == 1);
            if (katMuzika != null && katMuzika.Naziv != "Muzika")
                katMuzika.Naziv = "Muzika";

            if (ctx.ChangeTracker.HasChanges()) await ctx.SaveChangesAsync();

            if (await ctx.Dogadjaji.AnyAsync())
            {
                logger.LogInformation("Demo seed skipped: Dogadjaji already exist");
                return;
            }

            // ============ MJESTA (6) ============
            if (!await ctx.Mjesta.AnyAsync())
            {
                ctx.Mjesta.AddRange(
                    new Mjesta { Id = 1, Naziv = "Zetra Olympic Hall", Adresa = "Alipašina bb", Grad = "Sarajevo", Kapacitet = 12000, Latitude = 43.8688, Longitude = 18.4131, ImaPristupZaInvalide = true, ImaParking = true, ImaHranu = true, ImaBar = true, Opis = "Multifunkcionalna dvorana za koncerte i sport.", ProsjecnaOcjena = 4.6m, BrojRecenzija = 128 },
                    new Mjesta { Id = 2, Naziv = "Skenderija", Adresa = "Terezija bb", Grad = "Sarajevo", Kapacitet = 6000, Latitude = 43.8547, Longitude = 18.4139, ImaPristupZaInvalide = true, ImaParking = true, ImaHranu = false, ImaBar = true, Opis = "Kulturno-sportski centar u srcu Sarajeva.", ProsjecnaOcjena = 4.3m, BrojRecenzija = 96 },
                    new Mjesta { Id = 3, Naziv = "Narodno pozorište Sarajevo", Adresa = "Obala Kulina bana 9", Grad = "Sarajevo", Kapacitet = 650, Latitude = 43.8577, Longitude = 18.4223, ImaPristupZaInvalide = true, ImaParking = false, ImaHranu = false, ImaBar = true, Opis = "Historijsko pozorište.", ProsjecnaOcjena = 4.8m, BrojRecenzija = 210 },
                    new Mjesta { Id = 4, Naziv = "Stadion Bilino Polje", Adresa = "Bulevar Kulina bana", Grad = "Zenica", Kapacitet = 15000, Latitude = 44.2000, Longitude = 17.9089, ImaPristupZaInvalide = true, ImaParking = true, ImaHranu = true, ImaBar = false, Opis = "Fudbalski stadion reprezentacije BiH.", ProsjecnaOcjena = 4.4m, BrojRecenzija = 175 },
                    new Mjesta { Id = 5, Naziv = "OKC Abrašević", Adresa = "Alekse Šantića 25", Grad = "Mostar", Kapacitet = 300, Latitude = 43.3438, Longitude = 17.8078, ImaPristupZaInvalide = false, ImaParking = false, ImaHranu = false, ImaBar = true, Opis = "Nezavisni kulturni centar.", ProsjecnaOcjena = 4.7m, BrojRecenzija = 84 },
                    new Mjesta { Id = 6, Naziv = "Banski dvor", Adresa = "Trg srpskih vladara 2", Grad = "Banja Luka", Kapacitet = 500, Latitude = 44.7722, Longitude = 17.1908, ImaPristupZaInvalide = true, ImaParking = true, ImaHranu = false, ImaBar = true, Opis = "Kulturni centar Banja Luke.", ProsjecnaOcjena = 4.5m, BrojRecenzija = 62 }
                );
                await SaveWithIdentityAsync(ctx, "Mjesta");
            }

            // ============ ORGANIZATORI (5) ============
            if (!await ctx.Organizatori.AnyAsync())
            {
                ctx.Organizatori.AddRange(
                    new Organizatori { Id = 1, Naziv = "Balkan Live Events", Opis = "Organizacija koncerata regionalnih i svjetskih izvođača.", Grad = "Sarajevo", IsVerifikovan = true, IsTopOrganizator = true, BrojDogadjaja = 42, BrojPratitelja = 8500, ProsjecnaOcjena = 4.7m, KontaktEmail = "info@balkanlive.ba", KontaktTelefon = "+387 33 111 222", WebStranica = "https://balkanlive.ba", KorisnikId = 3 },
                    new Organizatori { Id = 2, Naziv = "Sarajevo Film Festival", Opis = "Vodeći filmski festival u regiji.", Grad = "Sarajevo", IsVerifikovan = true, IsTopOrganizator = true, BrojDogadjaja = 28, BrojPratitelja = 15200, ProsjecnaOcjena = 4.9m, KontaktEmail = "info@sff.ba", KontaktTelefon = "+387 33 209 411", WebStranica = "https://sff.ba" },
                    new Organizatori { Id = 3, Naziv = "MESS produkcija", Opis = "Pozorišni festival i produkcija.", Grad = "Sarajevo", IsVerifikovan = true, IsTopOrganizator = false, BrojDogadjaja = 18, BrojPratitelja = 4300, ProsjecnaOcjena = 4.6m, KontaktEmail = "kontakt@mess.ba", KontaktTelefon = "+387 33 226 673", WebStranica = "https://mess.ba" },
                    new Organizatori { Id = 4, Naziv = "NS Sport", Opis = "Sportski događaji i utakmice.", Grad = "Zenica", IsVerifikovan = true, IsTopOrganizator = false, BrojDogadjaja = 35, BrojPratitelja = 3100, ProsjecnaOcjena = 4.3m, KontaktEmail = "office@nssport.ba", KontaktTelefon = "+387 32 445 100" },
                    new Organizatori { Id = 5, Naziv = "Mostar Summer Fest", Opis = "Ljetni festival u Mostaru.", Grad = "Mostar", IsVerifikovan = false, IsTopOrganizator = false, BrojDogadjaja = 8, BrojPratitelja = 1200, ProsjecnaOcjena = 4.4m, KontaktEmail = "hello@mostarsummer.ba", KontaktTelefon = "+387 36 333 444", WebStranica = "https://mostarsummer.ba" }
                );
                await SaveWithIdentityAsync(ctx, "Organizatori");
            }

            // ============ IZVODJACI (10) ============
            ctx.Izvodjaci.AddRange(
                new Izvodjaci { Id = 1, Ime = "Dino Merlin", Biografija = "Legendarni bosanski kantautor.", Zanr = "Pop", BrojPratitelja = 45000, ProsjecnaOcjena = 4.8m },
                new Izvodjaci { Id = 2, Ime = "Bijelo Dugme", Biografija = "Kultni rock bend s prostora bivše Jugoslavije.", Zanr = "Rock", BrojPratitelja = 38000, ProsjecnaOcjena = 4.7m },
                new Izvodjaci { Id = 3, Ime = "Halid Bešlić", Biografija = "Kralj narodne muzike.", Zanr = "Folk", BrojPratitelja = 52000, ProsjecnaOcjena = 4.9m },
                new Izvodjaci { Id = 4, Ime = "Nedžad Salković", Biografija = "Sevdah izvođač.", Zanr = "Sevdah", BrojPratitelja = 21000, ProsjecnaOcjena = 4.6m },
                new Izvodjaci { Id = 5, Ime = "Elemental", Biografija = "Hrvatski hip-hop kolektiv.", Zanr = "Hip-Hop", BrojPratitelja = 28000, ProsjecnaOcjena = 4.5m },
                new Izvodjaci { Id = 6, Ime = "Marko Perković Thompson", Biografija = "Rock izvođač.", Zanr = "Rock", BrojPratitelja = 30000, ProsjecnaOcjena = 4.4m },
                new Izvodjaci { Id = 7, Ime = "Zdravko Čolić", Biografija = "Regionalni pop legenda.", Zanr = "Pop", BrojPratitelja = 41000, ProsjecnaOcjena = 4.7m },
                new Izvodjaci { Id = 8, Ime = "DJ Umek", Biografija = "Slovenački electronic DJ.", Zanr = "Elektronska", BrojPratitelja = 15000, ProsjecnaOcjena = 4.5m },
                new Izvodjaci { Id = 9, Ime = "Amira Medunjanin", Biografija = "Bosanska jazz i sevdah pjevačica.", Zanr = "Jazz", BrojPratitelja = 12000, ProsjecnaOcjena = 4.8m },
                new Izvodjaci { Id = 10, Ime = "Nipplepeople", Biografija = "Stand-up komičari.", Zanr = "Komedija", BrojPratitelja = 8000, ProsjecnaOcjena = 4.5m }
            );
            await SaveWithIdentityAsync(ctx, "Izvodjaci");

            // ============ DOGADJAJI (20) ============
            var dogadjaji = new List<Dogadjaji>
            {
                new() { Id = 1,  Naziv = "Dino Merlin — Live", KratakOpis = "Legendarni koncert", Opis = "Veliki koncert Dine Merlina u Zetri.", Datum = new DateTime(2025, 2, 15), Vrijeme = new TimeSpan(20,0,0), MjestoId = 1, OrganizatorId = 2, Status = "Zavrsen", BrojPregleda = 850, DatumKreiranja = new DateTime(2025, 1, 1), IsFeatured = true },
                new() { Id = 2,  Naziv = "Bijelo Dugme Reunion", KratakOpis = "Povratak legendi", Opis = "Reunion turneja.", Datum = new DateTime(2025, 3, 20), Vrijeme = new TimeSpan(21,0,0), MjestoId = 4, OrganizatorId = 2, Status = "Zavrsen", BrojPregleda = 720, DatumKreiranja = new DateTime(2025, 2, 1) },
                new() { Id = 3,  Naziv = "Sarajevo Film Festival — Otvorenje", KratakOpis = "SFF 2025", Opis = "Otvaranje festivala.", Datum = new DateTime(2025, 4, 10), Vrijeme = new TimeSpan(20,0,0), MjestoId = 3, OrganizatorId = 2, Status = "Zavrsen", BrojPregleda = 620, DatumKreiranja = new DateTime(2025, 3, 5) },
                new() { Id = 4,  Naziv = "BiH — Hrvatska prijateljska", KratakOpis = "Fudbal", Opis = "Prijateljska utakmica.", Datum = new DateTime(2025, 5, 5), Vrijeme = new TimeSpan(19,0,0), MjestoId = 4, OrganizatorId = 4, Status = "Zavrsen", BrojPregleda = 1200, DatumKreiranja = new DateTime(2025, 4, 1) },
                new() { Id = 5,  Naziv = "MESS predstava: Čekajući Godoa", KratakOpis = "Klasika", Opis = "Beckett u režiji.", Datum = new DateTime(2025, 6, 18), Vrijeme = new TimeSpan(19,30,0), MjestoId = 3, OrganizatorId = 3, Status = "Zavrsen", BrojPregleda = 300, DatumKreiranja = new DateTime(2025, 5, 1) },
                new() { Id = 6,  Naziv = "Mostar Ljetni Fest 2025", KratakOpis = "Ljetni festival", Opis = "3-dnevni festival.", Datum = new DateTime(2025, 7, 22), Vrijeme = new TimeSpan(18,0,0), MjestoId = 5, OrganizatorId = 5, Status = "Zavrsen", BrojPregleda = 450, DatumKreiranja = new DateTime(2025, 6, 1) },
                new() { Id = 7,  Naziv = "Valentinovo Jazz Večer", KratakOpis = "Jazz", Opis = "Amira Medunjanin uživo.", Datum = new DateTime(2026, 2, 14), Vrijeme = new TimeSpan(21,0,0), MjestoId = 5, OrganizatorId = 5, Status = "Zavrsen", BrojPregleda = 380, DatumKreiranja = new DateTime(2026, 1, 5) },
                new() { Id = 8,  Naziv = "Nedžad Salković — Sevdah Noć", KratakOpis = "Sevdah", Opis = "Veče sevdaha u Banjaluci.", Datum = new DateTime(2026, 3, 8), Vrijeme = new TimeSpan(20,0,0), MjestoId = 6, OrganizatorId = 4, Status = "Zavrsen", BrojPregleda = 420, DatumKreiranja = new DateTime(2026, 2, 1) },
                new() { Id = 9,  Naziv = "Elemental — Turneja 2026", KratakOpis = "Hip-hop", Opis = "Regionalna turneja.", Datum = new DateTime(2026, 4, 15), Vrijeme = new TimeSpan(21,0,0), MjestoId = 1, OrganizatorId = 2, Status = "Zavrsen", BrojPregleda = 680, DatumKreiranja = new DateTime(2026, 3, 1), IsFeatured = true },
                new() { Id = 10, Naziv = "ABA Liga Finale", KratakOpis = "Košarka", Opis = "Finalni susret ABA lige.", Datum = new DateTime(2026, 5, 20), Vrijeme = new TimeSpan(19,0,0), MjestoId = 2, OrganizatorId = 4, Status = "Zavrsen", BrojPregleda = 900, DatumKreiranja = new DateTime(2026, 4, 1) },
                new() { Id = 11, Naziv = "Electric Night Sarajevo", KratakOpis = "Elektronska muzika", Opis = "DJ Umek uživo.", Datum = new DateTime(2026, 6, 10), Vrijeme = new TimeSpan(23,0,0), MjestoId = 2, OrganizatorId = 2, Status = "Zavrsen", BrojPregleda = 520, DatumKreiranja = new DateTime(2026, 5, 1) },
                new() { Id = 12, Naziv = "Stand-up Komedija Večer", KratakOpis = "Komedija", Opis = "Nipplepeople izvedba.", Datum = new DateTime(2026, 6, 25), Vrijeme = new TimeSpan(20,0,0), MjestoId = 3, OrganizatorId = 3, Status = "Zavrsen", BrojPregleda = 280, DatumKreiranja = new DateTime(2026, 5, 15) },
                new() { Id = 13, Naziv = "Sarajevo Beer Fest 2026", KratakOpis = "Ljetni festival", Opis = "5-dnevni festival piva i muzike.", Datum = new DateTime(2026, 7, 3), Vrijeme = new TimeSpan(18,0,0), MjestoId = 1, OrganizatorId = 5, Status = "Aktivan", BrojPregleda = 1500, DatumKreiranja = new DateTime(2026, 5, 1), IsFeatured = true },
                new() { Id = 14, Naziv = "IT Konferencija: Future Tech", KratakOpis = "IT konferencija", Opis = "Predavanja i workshop-i.", Datum = new DateTime(2026, 7, 10), Vrijeme = new TimeSpan(9,0,0), MjestoId = 6, OrganizatorId = 2, Status = "Aktivan", BrojPregleda = 400, DatumKreiranja = new DateTime(2026, 6, 1) },
                new() { Id = 15, Naziv = "ATP Sarajevo Open", KratakOpis = "Tenis turnir", Opis = "Međunarodni tenis turnir.", Datum = new DateTime(2026, 7, 18), Vrijeme = new TimeSpan(14,0,0), MjestoId = 4, OrganizatorId = 4, Status = "Aktivan", BrojPregleda = 350, DatumKreiranja = new DateTime(2026, 5, 15) },
                new() { Id = 16, Naziv = "Halid Bešlić — Legenda uživo", KratakOpis = "Folk koncert", Opis = "Halid Bešlić.", Datum = new DateTime(2026, 8, 5), Vrijeme = new TimeSpan(20,0,0), MjestoId = 1, OrganizatorId = 2, Status = "Aktivan", BrojPregleda = 200, DatumKreiranja = new DateTime(2026, 6, 1), IsFeatured = true },
                new() { Id = 17, Naziv = "BiH — Turska kvalifikacije", KratakOpis = "Fudbal", Opis = "EURO kvalifikacije.", Datum = new DateTime(2026, 8, 20), Vrijeme = new TimeSpan(20,45,0), MjestoId = 4, OrganizatorId = 4, Status = "Aktivan", BrojPregleda = 150, DatumKreiranja = new DateTime(2026, 6, 15) },
                new() { Id = 18, Naziv = "Zdravko Čolić — Jesenji koncert", KratakOpis = "Pop koncert", Opis = "Zdravko Čolić.", Datum = new DateTime(2026, 9, 10), Vrijeme = new TimeSpan(20,0,0), MjestoId = 2, OrganizatorId = 2, Status = "Aktivan", BrojPregleda = 80, DatumKreiranja = new DateTime(2026, 7, 1) },
                new() { Id = 19, Naziv = "Pozorišna sezona — Otvorenje", KratakOpis = "Pozorište", Opis = "Otvorenje sezone.", Datum = new DateTime(2026, 10, 15), Vrijeme = new TimeSpan(19,30,0), MjestoId = 3, OrganizatorId = 3, Status = "Nacrt", BrojPregleda = 20, DatumKreiranja = new DateTime(2026, 7, 1) },
                new() { Id = 20, Naziv = "Novogodišnji koncert 2027", KratakOpis = "Koncert", Opis = "Doček Nove godine.", Datum = new DateTime(2026, 12, 31), Vrijeme = new TimeSpan(22,0,0), MjestoId = 1, OrganizatorId = 2, Status = "Nacrt", BrojPregleda = 10, DatumKreiranja = new DateTime(2026, 7, 10) },
            };
            ctx.Dogadjaji.AddRange(dogadjaji);
            await SaveWithIdentityAsync(ctx, "Dogadjaji");

            // ============ DOGADJAJI KATEGORIJE (28) ============
            var validKatIds = await ctx.Kategorije.Select(k => k.Id).ToListAsync();
            var validKatSet = new HashSet<int>(validKatIds);
            var dogKatPairs = new (int, int)[]
            {
                (1,1),(1,7), (2,1),(2,8), (3,4), (4,2),(4,12), (5,3), (6,4),
                (7,1),(7,11), (8,1),(8,8), (9,1),(9,9), (10,2),(10,13), (11,1),(11,10),
                (12,5), (13,4), (14,6), (15,2),(15,14), (16,1),(16,8),
                (17,2),(17,12), (18,1),(18,7), (19,3), (20,1)
            };
            foreach (var (d, k) in dogKatPairs)
            {
                if (validKatSet.Contains(k))
                    ctx.DogadjajiKategorije.Add(new DogadjajiKategorije { DogadjajId = d, KategorijaId = k });
            }
            await ctx.SaveChangesAsync();

            // ============ DOGADJAJI IZVODJACI (13) ============
            var lineup = new (int Dog, int Izv, string Scena, TimeSpan Vrijeme)[]
            {
                (1,1,"Main", new TimeSpan(20,0,0)),
                (2,2,"Main", new TimeSpan(21,0,0)),
                (5,10,"Main", new TimeSpan(19,30,0)),
                (7,9,"Main", new TimeSpan(21,0,0)),
                (8,4,"Main", new TimeSpan(20,0,0)),
                (9,5,"Main", new TimeSpan(21,0,0)),
                (11,8,"Main", new TimeSpan(23,0,0)),
                (12,10,"Main", new TimeSpan(20,0,0)),
                (13,1,"Main", new TimeSpan(20,0,0)),
                (13,7,"Second", new TimeSpan(22,0,0)),
                (16,3,"Main", new TimeSpan(20,0,0)),
                (18,7,"Main", new TimeSpan(20,0,0)),
                (20,1,"Main", new TimeSpan(22,0,0))
            };
            foreach (var l in lineup)
            {
                ctx.DogadjajiIzvodjaci.Add(new DogadjajiIzvodjaci
                {
                    DogadjajId = l.Dog,
                    IzvodjacId = l.Izv,
                    Scena = l.Scena,
                    VrijemeNastupa = l.Vrijeme
                });
            }
            await ctx.SaveChangesAsync();

            // ============ TIPOVI KARATA (30) ============
            var tipovi = new List<TipoviKarata>
            {
                new() { Id = 1,  DogadjajId = 1,  Naziv = "Parter", Cijena = 40,  UkupnoKarata = 800,  Boja = "#8B5CF6" },
                new() { Id = 2,  DogadjajId = 1,  Naziv = "VIP",    Cijena = 90,  UkupnoKarata = 200,  Boja = "#F59E0B" },
                new() { Id = 3,  DogadjajId = 2,  Naziv = "Parter", Cijena = 45,  UkupnoKarata = 700,  Boja = "#8B5CF6" },
                new() { Id = 4,  DogadjajId = 2,  Naziv = "Tribina",Cijena = 30,  UkupnoKarata = 500,  Boja = "#0EA5E9" },
                new() { Id = 5,  DogadjajId = 3,  Naziv = "Standard", Cijena = 25, UkupnoKarata = 600, Boja = "#8B5CF6" },
                new() { Id = 6,  DogadjajId = 4,  Naziv = "Zapad",  Cijena = 35,  UkupnoKarata = 800,  Boja = "#8B5CF6" },
                new() { Id = 7,  DogadjajId = 4,  Naziv = "Istok",  Cijena = 35,  UkupnoKarata = 800,  Boja = "#0EA5E9" },
                new() { Id = 8,  DogadjajId = 5,  Naziv = "Parter", Cijena = 20,  UkupnoKarata = 300,  Boja = "#8B5CF6" },
                new() { Id = 9,  DogadjajId = 6,  Naziv = "Dnevna", Cijena = 30,  UkupnoKarata = 500,  Boja = "#8B5CF6" },
                new() { Id = 10, DogadjajId = 6,  Naziv = "Pass 3d",Cijena = 70,  UkupnoKarata = 300,  Boja = "#F59E0B" },
                new() { Id = 11, DogadjajId = 7,  Naziv = "Standard",Cijena = 35, UkupnoKarata = 400,  Boja = "#8B5CF6" },
                new() { Id = 12, DogadjajId = 8,  Naziv = "Parter", Cijena = 40,  UkupnoKarata = 500,  Boja = "#8B5CF6" },
                new() { Id = 13, DogadjajId = 9,  Naziv = "Parter", Cijena = 50,  UkupnoKarata = 700,  Boja = "#8B5CF6" },
                new() { Id = 14, DogadjajId = 9,  Naziv = "VIP",    Cijena = 100, UkupnoKarata = 150,  Boja = "#F59E0B" },
                new() { Id = 15, DogadjajId = 10, Naziv = "Tribina",Cijena = 30,  UkupnoKarata = 900,  Boja = "#8B5CF6" },
                new() { Id = 16, DogadjajId = 10, Naziv = "VIP",    Cijena = 80,  UkupnoKarata = 200,  Boja = "#F59E0B" },
                new() { Id = 17, DogadjajId = 11, Naziv = "Standard",Cijena = 35, UkupnoKarata = 600,  Boja = "#8B5CF6" },
                new() { Id = 18, DogadjajId = 12, Naziv = "Ulaz",   Cijena = 25,  UkupnoKarata = 300,  Boja = "#8B5CF6" },
                new() { Id = 19, DogadjajId = 13, Naziv = "Dnevna", Cijena = 20,  UkupnoKarata = 1500, Boja = "#8B5CF6" },
                new() { Id = 20, DogadjajId = 13, Naziv = "Pass 5d",Cijena = 80,  UkupnoKarata = 500,  Boja = "#F59E0B" },
                new() { Id = 21, DogadjajId = 14, Naziv = "Standard",Cijena = 60, UkupnoKarata = 300,  Boja = "#8B5CF6" },
                new() { Id = 22, DogadjajId = 14, Naziv = "VIP",    Cijena = 150, UkupnoKarata = 100,  Boja = "#F59E0B" },
                new() { Id = 23, DogadjajId = 15, Naziv = "Dnevna", Cijena = 30,  UkupnoKarata = 400,  Boja = "#8B5CF6" },
                new() { Id = 24, DogadjajId = 16, Naziv = "Parter", Cijena = 50,  UkupnoKarata = 800,  Boja = "#8B5CF6" },
                new() { Id = 25, DogadjajId = 16, Naziv = "VIP",    Cijena = 120, UkupnoKarata = 200,  Boja = "#F59E0B" },
                new() { Id = 26, DogadjajId = 17, Naziv = "Sjever", Cijena = 25,  UkupnoKarata = 700,  Boja = "#8B5CF6" },
                new() { Id = 27, DogadjajId = 18, Naziv = "Parter", Cijena = 55,  UkupnoKarata = 600,  Boja = "#8B5CF6" },
                new() { Id = 28, DogadjajId = 19, Naziv = "Standard",Cijena = 30, UkupnoKarata = 400,  Boja = "#8B5CF6" },
                new() { Id = 29, DogadjajId = 20, Naziv = "Parter", Cijena = 60,  UkupnoKarata = 500,  Boja = "#8B5CF6" },
                new() { Id = 30, DogadjajId = 20, Naziv = "VIP",    Cijena = 140, UkupnoKarata = 200,  Boja = "#F59E0B" }
            };
            ctx.TipoviKarata.AddRange(tipovi);
            await SaveWithIdentityAsync(ctx, "TipoviKarata");

            // Materijaliziraj tipove u dict radi cijena/dogId
            var tipDict = tipovi.ToDictionary(t => t.Id);
            var dogProdanoAgg = new Dictionary<int, int>();
            var tipProdanoAgg = new Dictionary<int, int>();

            // ============ NARUDZBE + STAVKE + KARTE (90 iteracija) ============
            var baseDate = new DateTime(2026, 7, 12);
            int totalNarudzbe = 0, totalKarte = 0;
            for (var n = 1; n <= 90; n++)
            {
                var tk = ((n * 7) % 30) + 1;
                var kol = ((n * 3) % 3) + 1;
                var userId = n % 2 == 0 ? 2 : 3;
                var dat = baseDate.AddDays(-1 * ((n * 5) % 540));
                var status = n % 15 == 0 ? "Refunded" : (n % 11 == 0 ? "Pending" : "Paid");

                var tip = tipDict[tk];
                var cijena = tip.Cijena;
                var medjuzbir = cijena * kol;

                var narudzba = new Narudzbe
                {
                    BrojNarudzbe = "DEMO-" + n.ToString("D3"),
                    KorisnikId = userId,
                    DatumNarudzbe = dat,
                    Medjuzbir = medjuzbir,
                    NaknadaZaUslugu = 0,
                    UkupanIznos = medjuzbir,
                    Status = status
                };
                ctx.Narudzbe.Add(narudzba);
                await ctx.SaveChangesAsync();

                var stavka = new NarudzbeStavke
                {
                    NarudzbaId = narudzba.Id,
                    TipKarteId = tk,
                    Kolicina = kol,
                    CijenaPoKomadu = cijena,
                    Ukupno = medjuzbir
                };
                ctx.NarudzbeStavke.Add(stavka);
                await ctx.SaveChangesAsync();

                if (status == "Paid")
                {
                    for (var k = 1; k <= kol; k++)
                    {
                        ctx.Karte.Add(new Karte
                        {
                            NarudzbaStavkaId = stavka.Id,
                            QRKod = $"QR-{narudzba.Id}-{stavka.Id}-{k}-{Guid.NewGuid()}",
                            IsKoristena = false
                        });
                        totalKarte++;
                    }
                    tipProdanoAgg[tk] = tipProdanoAgg.GetValueOrDefault(tk) + kol;
                    dogProdanoAgg[tip.DogadjajId] = dogProdanoAgg.GetValueOrDefault(tip.DogadjajId) + kol;
                }
                totalNarudzbe++;
            }
            await ctx.SaveChangesAsync();

            // Update agregata na TipoviKarata i Dogadjaji
            foreach (var kv in tipProdanoAgg)
            {
                var t = await ctx.TipoviKarata.FindAsync(kv.Key);
                if (t != null) t.ProdanoKarata += kv.Value;
            }
            foreach (var kv in dogProdanoAgg)
            {
                var d = await ctx.Dogadjaji.FindAsync(kv.Key);
                if (d != null) d.BrojProdanihKarata += kv.Value;
            }
            await ctx.SaveChangesAsync();

            // ============ RECENZIJE (20) ============
            var recenzije = new List<Recenzije>
            {
                new() { KorisnikId = 2, DogadjajId = 1,  Ocjena = 5, Tekst = "Fantastičan koncert, atmosfera na najvišem nivou!", Preporucuje = true,  DatumKreiranja = new DateTime(2025, 2, 16), BrojLajkova = 0, BrojKomentara = 0 },
                new() { KorisnikId = 2, DogadjajId = 2,  Ocjena = 4, Tekst = "Odlična reunion turneja, publika je bila oduševljena.", Preporucuje = true,  DatumKreiranja = new DateTime(2025, 3, 21), BrojLajkova = 0, BrojKomentara = 0 },
                new() { KorisnikId = 2, DogadjajId = 3,  Ocjena = 5, Tekst = "Otvorenje SFF-a je uvijek nezaboravno.", Preporucuje = true,  DatumKreiranja = new DateTime(2025, 4, 11), BrojLajkova = 0, BrojKomentara = 0 },
                new() { KorisnikId = 2, DogadjajId = 4,  Ocjena = 4, Tekst = "Dobra utakmica, samo je gužva bila prevelika.", Preporucuje = true,  DatumKreiranja = new DateTime(2025, 5, 6), BrojLajkova = 0, BrojKomentara = 0 },
                new() { KorisnikId = 2, DogadjajId = 5,  Ocjena = 5, Tekst = "Vrhunska izvedba, glumci fenomenalni.", Preporucuje = true,  DatumKreiranja = new DateTime(2025, 6, 19), BrojLajkova = 0, BrojKomentara = 0 },
                new() { KorisnikId = 2, DogadjajId = 6,  Ocjena = 3, Tekst = "Festival ok, ali organizacija je mogla bolje.", Preporucuje = false, DatumKreiranja = new DateTime(2025, 7, 23), BrojLajkova = 0,  BrojKomentara = 0 },
                new() { KorisnikId = 2, DogadjajId = 7,  Ocjena = 5, Tekst = "Amira Medunjanin je čarolija uživo.", Preporucuje = true,  DatumKreiranja = new DateTime(2026, 2, 15), BrojLajkova = 0, BrojKomentara = 0 },
                new() { KorisnikId = 2, DogadjajId = 8,  Ocjena = 4, Tekst = "Prava sevdah noć, uživo je nešto posebno.", Preporucuje = true,  DatumKreiranja = new DateTime(2026, 3, 9), BrojLajkova = 0, BrojKomentara = 0 },
                new() { KorisnikId = 2, DogadjajId = 9,  Ocjena = 5, Tekst = "Elemental je razvalio! Preporučujem svima.", Preporucuje = true,  DatumKreiranja = new DateTime(2026, 4, 16), BrojLajkova = 0, BrojKomentara = 0 },
                new() { KorisnikId = 2, DogadjajId = 10, Ocjena = 4, Tekst = "Odlična utakmica, VIP karte se isplate.", Preporucuje = true,  DatumKreiranja = new DateTime(2026, 5, 21), BrojLajkova = 0, BrojKomentara = 0 },
                new() { KorisnikId = 2, DogadjajId = 11, Ocjena = 5, Tekst = "DJ Umek — bravo Sarajevo!", Preporucuje = true,  DatumKreiranja = new DateTime(2026, 6, 11), BrojLajkova = 0, BrojKomentara = 0 },
                new() { KorisnikId = 2, DogadjajId = 12, Ocjena = 4, Tekst = "Nipplepeople su smiješni kao i uvijek.", Preporucuje = true,  DatumKreiranja = new DateTime(2026, 6, 26), BrojLajkova = 0, BrojKomentara = 0 },
                new() { KorisnikId = 3, DogadjajId = 1,  Ocjena = 4, Tekst = "Solidna izvedba, Merlin je klasika.", Preporucuje = true,  DatumKreiranja = new DateTime(2025, 2, 17), BrojLajkova = 0, BrojKomentara = 0 },
                new() { KorisnikId = 3, DogadjajId = 3,  Ocjena = 4, Tekst = "Sviđalo mi se otvorenje, ali dugačke pauze.", Preporucuje = true,  DatumKreiranja = new DateTime(2025, 4, 12), BrojLajkova = 0,  BrojKomentara = 0 },
                new() { KorisnikId = 3, DogadjajId = 9,  Ocjena = 5, Tekst = "Najbolji koncert godine za mene.", Preporucuje = true,  DatumKreiranja = new DateTime(2026, 4, 17), BrojLajkova = 0, BrojKomentara = 0 },
                new() { KorisnikId = 3, DogadjajId = 11, Ocjena = 3, Tekst = "Zvuk je bio glasan, ali energija dobra.", Preporucuje = true,  DatumKreiranja = new DateTime(2026, 6, 12), BrojLajkova = 0,  BrojKomentara = 0 },
                new() { KorisnikId = 2, DogadjajId = 13, Ocjena = 5, Tekst = "Već sam kupio kartu za sljedeću godinu!", Preporucuje = true,  DatumKreiranja = new DateTime(2026, 7, 5), BrojLajkova = 0, BrojKomentara = 0 },
                new() { KorisnikId = 2, DogadjajId = 14, Ocjena = 4, Tekst = "Odlična predavanja, networking na nivou.", Preporucuje = true,  DatumKreiranja = new DateTime(2026, 7, 11), BrojLajkova = 0,  BrojKomentara = 0 },
                new() { KorisnikId = 3, DogadjajId = 4,  Ocjena = 5, Tekst = "Reprezentacija napokon dobra igra.", Preporucuje = true,  DatumKreiranja = new DateTime(2025, 5, 7), BrojLajkova = 0, BrojKomentara = 0 },
                new() { KorisnikId = 3, DogadjajId = 6,  Ocjena = 4, Tekst = "Muzika i piva u savršenom balansu.", Preporucuje = true,  DatumKreiranja = new DateTime(2025, 7, 24), BrojLajkova = 0, BrojKomentara = 0 }
            };
            ctx.Recenzije.AddRange(recenzije);
            await ctx.SaveChangesAsync();

            // Update Dogadjaj ProsjecnaOcjena i BrojOcjena
            var agg = recenzije
                .GroupBy(r => r.DogadjajId)
                .Select(g => new { DogId = g.Key, Avg = (decimal)g.Average(x => x.Ocjena), Cnt = g.Count() })
                .ToList();
            foreach (var a in agg)
            {
                var d = await ctx.Dogadjaji.FindAsync(a.DogId);
                if (d != null)
                {
                    d.ProsjecnaOcjena = Math.Round(a.Avg, 2);
                    d.BrojOcjena = a.Cnt;
                }
            }
            await ctx.SaveChangesAsync();

            logger.LogInformation("Seed complete: {Dog} dogadjaja, {Nar} narudzbi, {Kar} karata, {Rec} recenzija",
                dogadjaji.Count, totalNarudzbe, totalKarte, recenzije.Count);
        }
        catch (Exception ex)
        {
            logger.LogError(ex, "Demo seed failed (non-fatal)");
        }
    }

    // Za tabele s IDENTITY kolonama moramo IDENTITY_INSERT ON da bi eksplicitne Id-jeve dopustili.
    private static async Task SaveWithIdentityAsync(GdjeIdesContext ctx, string tableName)
    {
        using var tx = await ctx.Database.BeginTransactionAsync();
        await ctx.Database.ExecuteSqlRawAsync($"SET IDENTITY_INSERT [{tableName}] ON");
        await ctx.SaveChangesAsync();
        await ctx.Database.ExecuteSqlRawAsync($"SET IDENTITY_INSERT [{tableName}] OFF");
        await tx.CommitAsync();
    }
}
