using GdjeIdes.Model.Models;
using Microsoft.EntityFrameworkCore;

namespace GdjeIdes.Service.Database;

public class GdjeIdesContext : DbContext
{
    public GdjeIdesContext(DbContextOptions<GdjeIdesContext> options) : base(options)
    {
    }

    public DbSet<Korisnici> Korisnici { get; set; }
    public DbSet<Uloge> Uloge { get; set; }
    public DbSet<KorisniciUloge> KorisniciUloge { get; set; }
    public DbSet<Kategorije> Kategorije { get; set; }
    public DbSet<Dogadjaji> Dogadjaji { get; set; }
    public DbSet<DogadjajiKategorije> DogadjajiKategorije { get; set; }
    public DbSet<DogadjajiIzvodjaci> DogadjajiIzvodjaci { get; set; }
    public DbSet<Izvodjaci> Izvodjaci { get; set; }
    public DbSet<Mjesta> Mjesta { get; set; }
    public DbSet<Organizatori> Organizatori { get; set; }
    public DbSet<TipoviKarata> TipoviKarata { get; set; }
    public DbSet<Narudzbe> Narudzbe { get; set; }
    public DbSet<NarudzbeStavke> NarudzbeStavke { get; set; }
    public DbSet<Karte> Karte { get; set; }
    public DbSet<Recenzije> Recenzije { get; set; }
    public DbSet<Pratitelji> Pratitelji { get; set; }
    public DbSet<PratiteljIzvodjaca> PratiteljiIzvodjaca { get; set; }
    public DbSet<PratiteljOrganizatora> PratiteljiOrganizatora { get; set; }
    public DbSet<Obavijesti> Obavijesti { get; set; }
    public DbSet<Vijesti> Vijesti { get; set; }
    public DbSet<Prijave> Prijave { get; set; }
    public DbSet<Favorit> Favoriti { get; set; }
    public DbSet<RecenzijaLajk> RecenzijeLajkovi { get; set; }
    public DbSet<RecenzijaKomentar> RecenzijeKomentari { get; set; }

    protected override void OnModelCreating(ModelBuilder modelBuilder)
    {
        base.OnModelCreating(modelBuilder);

        // Korisnici - Soft Delete
        modelBuilder.Entity<Korisnici>()
            .HasQueryFilter(k => !k.IsDeleted);

        modelBuilder.Entity<Korisnici>()
            .HasIndex(k => k.Email)
            .IsUnique();

        modelBuilder.Entity<Korisnici>()
            .HasIndex(k => k.KorisnickoIme)
            .IsUnique();

        // KorisniciUloge - Composite Key
        modelBuilder.Entity<KorisniciUloge>()
            .HasKey(ku => new { ku.KorisnikId, ku.UlogaId });

        modelBuilder.Entity<KorisniciUloge>()
            .HasOne(ku => ku.Korisnik)
            .WithMany(k => k.KorisniciUloge)
            .HasForeignKey(ku => ku.KorisnikId)
            .OnDelete(DeleteBehavior.Cascade);

        modelBuilder.Entity<KorisniciUloge>()
            .HasOne(ku => ku.Uloga)
            .WithMany(u => u.KorisniciUloge)
            .HasForeignKey(ku => ku.UlogaId)
            .OnDelete(DeleteBehavior.Cascade);

        // Kategorije - Self-referencing
        modelBuilder.Entity<Kategorije>()
            .HasOne(k => k.Parent)
            .WithMany(k => k.PodKategorije)
            .HasForeignKey(k => k.ParentId)
            .OnDelete(DeleteBehavior.Restrict);

        // Dogadjaji
        modelBuilder.Entity<Dogadjaji>()
            .HasOne(d => d.Mjesto)
            .WithMany(m => m.Dogadjaji)
            .HasForeignKey(d => d.MjestoId)
            .OnDelete(DeleteBehavior.Restrict);

        modelBuilder.Entity<Dogadjaji>()
            .HasOne(d => d.Organizator)
            .WithMany(o => o.Dogadjaji)
            .HasForeignKey(d => d.OrganizatorId)
            .OnDelete(DeleteBehavior.Restrict);

        modelBuilder.Entity<Dogadjaji>()
            .Property(d => d.MinCijena)
            .HasColumnType("decimal(18,2)");

        modelBuilder.Entity<Dogadjaji>()
            .Property(d => d.MaxCijena)
            .HasColumnType("decimal(18,2)");

        modelBuilder.Entity<Dogadjaji>()
            .Property(d => d.ProsjecnaOcjena)
            .HasColumnType("decimal(3,2)");

        // DogadjajiKategorije - Composite Key
        modelBuilder.Entity<DogadjajiKategorije>()
            .HasKey(dk => new { dk.DogadjajId, dk.KategorijaId });

        modelBuilder.Entity<DogadjajiKategorije>()
            .HasOne(dk => dk.Dogadjaj)
            .WithMany(d => d.DogadjajiKategorije)
            .HasForeignKey(dk => dk.DogadjajId)
            .OnDelete(DeleteBehavior.Cascade);

        modelBuilder.Entity<DogadjajiKategorije>()
            .HasOne(dk => dk.Kategorija)
            .WithMany(k => k.DogadjajiKategorije)
            .HasForeignKey(dk => dk.KategorijaId)
            .OnDelete(DeleteBehavior.Cascade);

        // DogadjajiIzvodjaci - Composite Key
        modelBuilder.Entity<DogadjajiIzvodjaci>()
            .HasKey(di => new { di.DogadjajId, di.IzvodjacId });

        modelBuilder.Entity<DogadjajiIzvodjaci>()
            .HasOne(di => di.Dogadjaj)
            .WithMany(d => d.DogadjajiIzvodjaci)
            .HasForeignKey(di => di.DogadjajId)
            .OnDelete(DeleteBehavior.Cascade);

        modelBuilder.Entity<DogadjajiIzvodjaci>()
            .HasOne(di => di.Izvodjac)
            .WithMany(i => i.DogadjajiIzvodjaci)
            .HasForeignKey(di => di.IzvodjacId)
            .OnDelete(DeleteBehavior.Cascade);

        // Izvodjaci
        modelBuilder.Entity<Izvodjaci>()
            .Property(i => i.ProsjecnaOcjena)
            .HasColumnType("decimal(3,2)");

        // Mjesta
        modelBuilder.Entity<Mjesta>()
            .Property(m => m.ProsjecnaOcjena)
            .HasColumnType("decimal(3,2)");

        // Organizatori
        modelBuilder.Entity<Organizatori>()
            .HasOne(o => o.Korisnik)
            .WithMany()
            .HasForeignKey(o => o.KorisnikId)
            .OnDelete(DeleteBehavior.SetNull);

        modelBuilder.Entity<Organizatori>()
            .Property(o => o.ProsjecnaOcjena)
            .HasColumnType("decimal(3,2)");

        // TipoviKarata
        modelBuilder.Entity<TipoviKarata>()
            .HasOne(tk => tk.Dogadjaj)
            .WithMany(d => d.TipoviKarata)
            .HasForeignKey(tk => tk.DogadjajId)
            .OnDelete(DeleteBehavior.Cascade);

        modelBuilder.Entity<TipoviKarata>()
            .Property(tk => tk.Cijena)
            .HasColumnType("decimal(18,2)");

        // Narudzbe
        modelBuilder.Entity<Narudzbe>()
            .HasOne(n => n.Korisnik)
            .WithMany(k => k.Narudzbe)
            .HasForeignKey(n => n.KorisnikId)
            .OnDelete(DeleteBehavior.Restrict);

        modelBuilder.Entity<Narudzbe>()
            .HasIndex(n => n.BrojNarudzbe)
            .IsUnique();

        modelBuilder.Entity<Narudzbe>()
            .Property(n => n.Medjuzbir)
            .HasColumnType("decimal(18,2)");

        modelBuilder.Entity<Narudzbe>()
            .Property(n => n.NaknadaZaUslugu)
            .HasColumnType("decimal(18,2)");

        modelBuilder.Entity<Narudzbe>()
            .Property(n => n.UkupanIznos)
            .HasColumnType("decimal(18,2)");

        // NarudzbeStavke
        modelBuilder.Entity<NarudzbeStavke>()
            .HasOne(ns => ns.Narudzba)
            .WithMany(n => n.Stavke)
            .HasForeignKey(ns => ns.NarudzbaId)
            .OnDelete(DeleteBehavior.Cascade);

        modelBuilder.Entity<NarudzbeStavke>()
            .HasOne(ns => ns.TipKarte)
            .WithMany(tk => tk.NarudzbeStavke)
            .HasForeignKey(ns => ns.TipKarteId)
            .OnDelete(DeleteBehavior.Restrict);

        modelBuilder.Entity<NarudzbeStavke>()
            .Property(ns => ns.CijenaPoKomadu)
            .HasColumnType("decimal(18,2)");

        modelBuilder.Entity<NarudzbeStavke>()
            .Property(ns => ns.Ukupno)
            .HasColumnType("decimal(18,2)");

        // Karte
        modelBuilder.Entity<Karte>()
            .HasOne(k => k.NarudzbaStavka)
            .WithMany(ns => ns.Karte)
            .HasForeignKey(k => k.NarudzbaStavkaId)
            .OnDelete(DeleteBehavior.Cascade);

        modelBuilder.Entity<Karte>()
            .HasIndex(k => k.QRKod)
            .IsUnique();

        // Recenzije
        modelBuilder.Entity<Recenzije>()
            .HasOne(r => r.Korisnik)
            .WithMany(k => k.Recenzije)
            .HasForeignKey(r => r.KorisnikId)
            .OnDelete(DeleteBehavior.Restrict);

        modelBuilder.Entity<Recenzije>()
            .HasOne(r => r.Dogadjaj)
            .WithMany(d => d.Recenzije)
            .HasForeignKey(r => r.DogadjajId)
            .OnDelete(DeleteBehavior.Cascade);

        modelBuilder.Entity<Recenzije>()
            .HasIndex(r => new { r.KorisnikId, r.DogadjajId })
            .IsUnique();

        // Pratitelji
        modelBuilder.Entity<Pratitelji>()
            .HasOne(p => p.Korisnik)
            .WithMany(k => k.Pratitelji)
            .HasForeignKey(p => p.KorisnikId)
            .OnDelete(DeleteBehavior.Restrict);

        modelBuilder.Entity<Pratitelji>()
            .HasOne(p => p.Pratitelj)
            .WithMany(k => k.Praceni)
            .HasForeignKey(p => p.PratiteljId)
            .OnDelete(DeleteBehavior.Cascade);

        modelBuilder.Entity<Pratitelji>()
            .HasIndex(p => new { p.KorisnikId, p.PratiteljId })
            .IsUnique();

        // PratiteljIzvodjaca
        modelBuilder.Entity<PratiteljIzvodjaca>()
            .HasOne(pi => pi.Korisnik)
            .WithMany(k => k.PraceniIzvodjaci)
            .HasForeignKey(pi => pi.KorisnikId)
            .OnDelete(DeleteBehavior.Cascade);

        modelBuilder.Entity<PratiteljIzvodjaca>()
            .HasOne(pi => pi.Izvodjac)
            .WithMany(i => i.Pratitelji)
            .HasForeignKey(pi => pi.IzvodjacId)
            .OnDelete(DeleteBehavior.Cascade);

        modelBuilder.Entity<PratiteljIzvodjaca>()
            .HasIndex(pi => new { pi.KorisnikId, pi.IzvodjacId })
            .IsUnique();

        // PratiteljOrganizatora
        modelBuilder.Entity<PratiteljOrganizatora>()
            .HasOne(po => po.Korisnik)
            .WithMany(k => k.PraceniOrganizatori)
            .HasForeignKey(po => po.KorisnikId)
            .OnDelete(DeleteBehavior.Cascade);

        modelBuilder.Entity<PratiteljOrganizatora>()
            .HasOne(po => po.Organizator)
            .WithMany(o => o.Pratitelji)
            .HasForeignKey(po => po.OrganizatorId)
            .OnDelete(DeleteBehavior.Cascade);

        modelBuilder.Entity<PratiteljOrganizatora>()
            .HasIndex(po => new { po.KorisnikId, po.OrganizatorId })
            .IsUnique();

        // Obavijesti
        modelBuilder.Entity<Obavijesti>()
            .HasOne(o => o.Primatelj)
            .WithMany(k => k.Obavijesti)
            .HasForeignKey(o => o.PrimateljId)
            .OnDelete(DeleteBehavior.Cascade);

        // Vijesti
        modelBuilder.Entity<Vijesti>()
            .HasOne(v => v.Autor)
            .WithMany()
            .HasForeignKey(v => v.AutorId)
            .OnDelete(DeleteBehavior.Restrict);

        modelBuilder.Entity<Vijesti>()
            .Property(v => v.SlikaPath)
            .HasColumnType("nvarchar(max)");

        // Prijave
        modelBuilder.Entity<Prijave>()
            .HasOne(p => p.Prijavio)
            .WithMany()
            .HasForeignKey(p => p.PrijavioId)
            .OnDelete(DeleteBehavior.Restrict);

        modelBuilder.Entity<Prijave>()
            .HasOne(p => p.Recenzija)
            .WithMany()
            .HasForeignKey(p => p.RecenzijaId)
            .OnDelete(DeleteBehavior.Cascade);

        modelBuilder.Entity<Prijave>()
            .HasOne(p => p.Obradio)
            .WithMany()
            .HasForeignKey(p => p.ObradioId)
            .OnDelete(DeleteBehavior.Restrict);

        // Favoriti - mapira se na postojeću tabelu 'Favoriti'
        modelBuilder.Entity<Favorit>(entity =>
        {
            entity.ToTable("Favoriti");
            entity.HasKey(f => f.Id);
            entity.HasIndex(f => new { f.KorisnikId, f.DogadjajId }).IsUnique();

            entity.HasOne(f => f.Korisnik)
                .WithMany()
                .HasForeignKey(f => f.KorisnikId)
                .OnDelete(DeleteBehavior.Cascade);

            entity.HasOne(f => f.Dogadjaj)
                .WithMany()
                .HasForeignKey(f => f.DogadjajId)
                .OnDelete(DeleteBehavior.Cascade);
        });

        // RecenzijeLajkovi - mapira se na postojeću tabelu
        modelBuilder.Entity<RecenzijaLajk>(entity =>
        {
            entity.ToTable("RecenzijeLajkovi");
            entity.HasKey(l => l.Id);
            entity.HasIndex(l => new { l.RecenzijaId, l.KorisnikId }).IsUnique();

            entity.HasOne(l => l.Recenzija)
                .WithMany()
                .HasForeignKey(l => l.RecenzijaId)
                .OnDelete(DeleteBehavior.Cascade);

            entity.HasOne(l => l.Korisnik)
                .WithMany()
                .HasForeignKey(l => l.KorisnikId)
                .OnDelete(DeleteBehavior.NoAction);
        });

        // RecenzijeKomentari - mapira se na postojeću tabelu
        modelBuilder.Entity<RecenzijaKomentar>(entity =>
        {
            entity.ToTable("RecenzijeKomentari");
            entity.HasKey(k => k.Id);

            entity.HasOne(k => k.Recenzija)
                .WithMany()
                .HasForeignKey(k => k.RecenzijaId)
                .OnDelete(DeleteBehavior.Cascade);

            entity.HasOne(k => k.Korisnik)
                .WithMany()
                .HasForeignKey(k => k.KorisnikId)
                .OnDelete(DeleteBehavior.NoAction);
        });

        // Seed Data
        SeedData(modelBuilder);
    }

    private void SeedData(ModelBuilder modelBuilder)
    {
        // Uloge
        modelBuilder.Entity<Uloge>().HasData(
            new Uloge { Id = 1, Naziv = "Administrator", Opis = "Administrator sistema" },
            new Uloge { Id = 2, Naziv = "Korisnik", Opis = "Registrovani korisnik" },
            new Uloge { Id = 3, Naziv = "Organizator", Opis = "Organizator događaja" }
        );

        // Test Users - Password for all: "test"
        // Salt: "dGVzdHNhbHQxMjM0NTY=" (base64 of "testsalt12345")
        // Hash computed from salt + "test"
        var testSalt = "dGVzdHNhbHQxMjM0NTY=";
        var testHash = "TASznTxMTE6UNpd4OVieVImzigTOWR1uYSTR+FRTsFo="; // SHA256(salt + "test")

        modelBuilder.Entity<Korisnici>().HasData(
            new Korisnici
            {
                Id = 1,
                Ime = "Admin",
                Prezime = "User",
                Email = "desktop@gdjeides.ba",
                KorisnickoIme = "desktop",
                LozinkaSalt = testSalt,
                LozinkaHash = testHash,
                DatumRegistracije = new DateTime(2024, 1, 1),
                IsDeleted = false,
                IsPremium = true,
                Lokacija = "Sarajevo"
            },
            new Korisnici
            {
                Id = 2,
                Ime = "Mobile",
                Prezime = "User",
                Email = "mobile@gdjeides.ba",
                KorisnickoIme = "mobile",
                LozinkaSalt = testSalt,
                LozinkaHash = testHash,
                DatumRegistracije = new DateTime(2024, 1, 1),
                IsDeleted = false,
                IsPremium = false,
                Lokacija = "Mostar"
            },
            new Korisnici
            {
                Id = 3,
                Ime = "Organizator",
                Prezime = "User",
                Email = "organizator@gdjeides.ba",
                KorisnickoIme = "organizator",
                LozinkaSalt = testSalt,
                LozinkaHash = testHash,
                DatumRegistracije = new DateTime(2024, 1, 1),
                IsDeleted = false,
                IsPremium = true,
                Lokacija = "Banja Luka"
            }
        );

        // Korisnici Uloge
        modelBuilder.Entity<KorisniciUloge>().HasData(
            new KorisniciUloge { KorisnikId = 1, UlogaId = 1, DatumDodjele = new DateTime(2024, 1, 1) }, // desktop - Admin
            new KorisniciUloge { KorisnikId = 2, UlogaId = 2, DatumDodjele = new DateTime(2024, 1, 1) }, // mobile - Korisnik
            new KorisniciUloge { KorisnikId = 3, UlogaId = 3, DatumDodjele = new DateTime(2024, 1, 1) }  // organizator - Organizator
        );

        // Kategorije
        modelBuilder.Entity<Kategorije>().HasData(
            new Kategorije { Id = 1, Naziv = "Muzika", Ikona = "music_note" },
            new Kategorije { Id = 2, Naziv = "Sport", Ikona = "sports_soccer" },
            new Kategorije { Id = 3, Naziv = "Pozorište", Ikona = "theater_comedy" },
            new Kategorije { Id = 4, Naziv = "Festivali", Ikona = "festival" },
            new Kategorije { Id = 5, Naziv = "Komedija", Ikona = "sentiment_very_satisfied" },
            new Kategorije { Id = 6, Naziv = "Konferencije", Ikona = "groups" },
            // Pod-kategorije za Koncerte
            new Kategorije { Id = 7, Naziv = "Pop/Rock", Ikona = "music_note", ParentId = 1 },
            new Kategorije { Id = 8, Naziv = "Folk", Ikona = "music_note", ParentId = 1 },
            new Kategorije { Id = 9, Naziv = "Hip-Hop/Rap", Ikona = "music_note", ParentId = 1 },
            new Kategorije { Id = 10, Naziv = "Elektronska muzika", Ikona = "music_note", ParentId = 1 },
            new Kategorije { Id = 11, Naziv = "Jazz/Blues", Ikona = "music_note", ParentId = 1 },
            // Pod-kategorije za Sport
            new Kategorije { Id = 12, Naziv = "Fudbal", Ikona = "sports_soccer", ParentId = 2 },
            new Kategorije { Id = 13, Naziv = "Košarka", Ikona = "sports_basketball", ParentId = 2 },
            new Kategorije { Id = 14, Naziv = "Tenis", Ikona = "sports_tennis", ParentId = 2 }
        );

        // Mjesta i Organizatori se seedaju kroz DataSeeder (C# EF-based seed) na startup-u.
    }
}
