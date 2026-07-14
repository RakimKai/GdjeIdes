using System;
using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

#pragma warning disable CA1814 // Prefer jagged arrays over multidimensional

namespace GdjeIdes.Service.Migrations
{
    /// <inheritdoc />
    public partial class InitialCreate : Migration
    {
        /// <inheritdoc />
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.CreateTable(
                name: "Izvodjaci",
                columns: table => new
                {
                    Id = table.Column<int>(type: "int", nullable: false)
                        .Annotation("SqlServer:Identity", "1, 1"),
                    Ime = table.Column<string>(type: "nvarchar(max)", nullable: false),
                    Biografija = table.Column<string>(type: "nvarchar(max)", nullable: true),
                    Zanr = table.Column<string>(type: "nvarchar(max)", nullable: true),
                    Slika = table.Column<byte[]>(type: "varbinary(max)", nullable: true),
                    HeroSlika = table.Column<string>(type: "nvarchar(max)", nullable: true),
                    BrojPratitelja = table.Column<int>(type: "int", nullable: false),
                    ProsjecnaOcjena = table.Column<decimal>(type: "decimal(3,2)", nullable: false),
                    InstagramUrl = table.Column<string>(type: "nvarchar(max)", nullable: true),
                    YouTubeUrl = table.Column<string>(type: "nvarchar(max)", nullable: true),
                    SpotifyUrl = table.Column<string>(type: "nvarchar(max)", nullable: true)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_Izvodjaci", x => x.Id);
                });

            migrationBuilder.CreateTable(
                name: "Kategorije",
                columns: table => new
                {
                    Id = table.Column<int>(type: "int", nullable: false)
                        .Annotation("SqlServer:Identity", "1, 1"),
                    Naziv = table.Column<string>(type: "nvarchar(max)", nullable: false),
                    Ikona = table.Column<string>(type: "nvarchar(max)", nullable: true),
                    ParentId = table.Column<int>(type: "int", nullable: true)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_Kategorije", x => x.Id);
                    table.ForeignKey(
                        name: "FK_Kategorije_Kategorije_ParentId",
                        column: x => x.ParentId,
                        principalTable: "Kategorije",
                        principalColumn: "Id",
                        onDelete: ReferentialAction.Restrict);
                });

            migrationBuilder.CreateTable(
                name: "Korisnici",
                columns: table => new
                {
                    Id = table.Column<int>(type: "int", nullable: false)
                        .Annotation("SqlServer:Identity", "1, 1"),
                    Ime = table.Column<string>(type: "nvarchar(max)", nullable: false),
                    Prezime = table.Column<string>(type: "nvarchar(max)", nullable: false),
                    Email = table.Column<string>(type: "nvarchar(450)", nullable: false),
                    KorisnickoIme = table.Column<string>(type: "nvarchar(450)", nullable: false),
                    LozinkaHash = table.Column<string>(type: "nvarchar(max)", nullable: false),
                    LozinkaSalt = table.Column<string>(type: "nvarchar(max)", nullable: false),
                    Telefon = table.Column<string>(type: "nvarchar(max)", nullable: true),
                    Slika = table.Column<byte[]>(type: "varbinary(max)", nullable: true),
                    DatumRegistracije = table.Column<DateTime>(type: "datetime2", nullable: false),
                    IsPremium = table.Column<bool>(type: "bit", nullable: false),
                    IsDeleted = table.Column<bool>(type: "bit", nullable: false),
                    Lokacija = table.Column<string>(type: "nvarchar(max)", nullable: true),
                    StripeCustomerId = table.Column<string>(type: "nvarchar(max)", nullable: true)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_Korisnici", x => x.Id);
                });

            migrationBuilder.CreateTable(
                name: "Mjesta",
                columns: table => new
                {
                    Id = table.Column<int>(type: "int", nullable: false)
                        .Annotation("SqlServer:Identity", "1, 1"),
                    Naziv = table.Column<string>(type: "nvarchar(max)", nullable: false),
                    Adresa = table.Column<string>(type: "nvarchar(max)", nullable: false),
                    Grad = table.Column<string>(type: "nvarchar(max)", nullable: false),
                    Kapacitet = table.Column<int>(type: "int", nullable: false),
                    Latitude = table.Column<double>(type: "float", nullable: true),
                    Longitude = table.Column<double>(type: "float", nullable: true),
                    Slika = table.Column<byte[]>(type: "varbinary(max)", nullable: true),
                    HeroSlika = table.Column<string>(type: "nvarchar(max)", nullable: true),
                    ImaPristupZaInvalide = table.Column<bool>(type: "bit", nullable: false),
                    ImaParking = table.Column<bool>(type: "bit", nullable: false),
                    ImaHranu = table.Column<bool>(type: "bit", nullable: false),
                    ImaBar = table.Column<bool>(type: "bit", nullable: false),
                    Opis = table.Column<string>(type: "nvarchar(max)", nullable: true),
                    ProsjecnaOcjena = table.Column<decimal>(type: "decimal(3,2)", nullable: false),
                    BrojRecenzija = table.Column<int>(type: "int", nullable: false)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_Mjesta", x => x.Id);
                });

            migrationBuilder.CreateTable(
                name: "Uloge",
                columns: table => new
                {
                    Id = table.Column<int>(type: "int", nullable: false)
                        .Annotation("SqlServer:Identity", "1, 1"),
                    Naziv = table.Column<string>(type: "nvarchar(max)", nullable: false),
                    Opis = table.Column<string>(type: "nvarchar(max)", nullable: true)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_Uloge", x => x.Id);
                });

            migrationBuilder.CreateTable(
                name: "Narudzbe",
                columns: table => new
                {
                    Id = table.Column<int>(type: "int", nullable: false)
                        .Annotation("SqlServer:Identity", "1, 1"),
                    BrojNarudzbe = table.Column<string>(type: "nvarchar(450)", nullable: false),
                    KorisnikId = table.Column<int>(type: "int", nullable: false),
                    DatumNarudzbe = table.Column<DateTime>(type: "datetime2", nullable: false),
                    Medjuzbir = table.Column<decimal>(type: "decimal(18,2)", nullable: false),
                    NaknadaZaUslugu = table.Column<decimal>(type: "decimal(18,2)", nullable: false),
                    UkupanIznos = table.Column<decimal>(type: "decimal(18,2)", nullable: false),
                    Status = table.Column<string>(type: "nvarchar(max)", nullable: false),
                    StripePaymentIntentId = table.Column<string>(type: "nvarchar(max)", nullable: true),
                    StripeSessionId = table.Column<string>(type: "nvarchar(max)", nullable: true),
                    PromoKod = table.Column<string>(type: "nvarchar(max)", nullable: true)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_Narudzbe", x => x.Id);
                    table.ForeignKey(
                        name: "FK_Narudzbe_Korisnici_KorisnikId",
                        column: x => x.KorisnikId,
                        principalTable: "Korisnici",
                        principalColumn: "Id",
                        onDelete: ReferentialAction.Restrict);
                });

            migrationBuilder.CreateTable(
                name: "Obavijesti",
                columns: table => new
                {
                    Id = table.Column<int>(type: "int", nullable: false)
                        .Annotation("SqlServer:Identity", "1, 1"),
                    PrimateljId = table.Column<int>(type: "int", nullable: false),
                    Tip = table.Column<string>(type: "nvarchar(max)", nullable: false),
                    Naslov = table.Column<string>(type: "nvarchar(max)", nullable: false),
                    Poruka = table.Column<string>(type: "nvarchar(max)", nullable: true),
                    ActionUrl = table.Column<string>(type: "nvarchar(max)", nullable: true),
                    RelatedEntityId = table.Column<int>(type: "int", nullable: true),
                    DatumKreiranja = table.Column<DateTime>(type: "datetime2", nullable: false),
                    IsRead = table.Column<bool>(type: "bit", nullable: false)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_Obavijesti", x => x.Id);
                    table.ForeignKey(
                        name: "FK_Obavijesti_Korisnici_PrimateljId",
                        column: x => x.PrimateljId,
                        principalTable: "Korisnici",
                        principalColumn: "Id",
                        onDelete: ReferentialAction.Cascade);
                });

            migrationBuilder.CreateTable(
                name: "Organizatori",
                columns: table => new
                {
                    Id = table.Column<int>(type: "int", nullable: false)
                        .Annotation("SqlServer:Identity", "1, 1"),
                    Naziv = table.Column<string>(type: "nvarchar(max)", nullable: false),
                    Opis = table.Column<string>(type: "nvarchar(max)", nullable: true),
                    Logo = table.Column<byte[]>(type: "varbinary(max)", nullable: true),
                    Grad = table.Column<string>(type: "nvarchar(max)", nullable: true),
                    IsVerifikovan = table.Column<bool>(type: "bit", nullable: false),
                    IsTopOrganizator = table.Column<bool>(type: "bit", nullable: false),
                    BrojDogadjaja = table.Column<int>(type: "int", nullable: false),
                    BrojPratitelja = table.Column<int>(type: "int", nullable: false),
                    ProsjecnaOcjena = table.Column<decimal>(type: "decimal(3,2)", nullable: false),
                    KontaktEmail = table.Column<string>(type: "nvarchar(max)", nullable: true),
                    KontaktTelefon = table.Column<string>(type: "nvarchar(max)", nullable: true),
                    WebStranica = table.Column<string>(type: "nvarchar(max)", nullable: true),
                    KorisnikId = table.Column<int>(type: "int", nullable: true)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_Organizatori", x => x.Id);
                    table.ForeignKey(
                        name: "FK_Organizatori_Korisnici_KorisnikId",
                        column: x => x.KorisnikId,
                        principalTable: "Korisnici",
                        principalColumn: "Id",
                        onDelete: ReferentialAction.SetNull);
                });

            migrationBuilder.CreateTable(
                name: "Pratitelji",
                columns: table => new
                {
                    Id = table.Column<int>(type: "int", nullable: false)
                        .Annotation("SqlServer:Identity", "1, 1"),
                    KorisnikId = table.Column<int>(type: "int", nullable: false),
                    PratiteljId = table.Column<int>(type: "int", nullable: false),
                    DatumPracenja = table.Column<DateTime>(type: "datetime2", nullable: false)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_Pratitelji", x => x.Id);
                    table.ForeignKey(
                        name: "FK_Pratitelji_Korisnici_KorisnikId",
                        column: x => x.KorisnikId,
                        principalTable: "Korisnici",
                        principalColumn: "Id",
                        onDelete: ReferentialAction.Restrict);
                    table.ForeignKey(
                        name: "FK_Pratitelji_Korisnici_PratiteljId",
                        column: x => x.PratiteljId,
                        principalTable: "Korisnici",
                        principalColumn: "Id",
                        onDelete: ReferentialAction.Cascade);
                });

            migrationBuilder.CreateTable(
                name: "PratiteljiIzvodjaca",
                columns: table => new
                {
                    Id = table.Column<int>(type: "int", nullable: false)
                        .Annotation("SqlServer:Identity", "1, 1"),
                    KorisnikId = table.Column<int>(type: "int", nullable: false),
                    IzvodjacId = table.Column<int>(type: "int", nullable: false),
                    DatumPracenja = table.Column<DateTime>(type: "datetime2", nullable: false)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_PratiteljiIzvodjaca", x => x.Id);
                    table.ForeignKey(
                        name: "FK_PratiteljiIzvodjaca_Izvodjaci_IzvodjacId",
                        column: x => x.IzvodjacId,
                        principalTable: "Izvodjaci",
                        principalColumn: "Id",
                        onDelete: ReferentialAction.Cascade);
                    table.ForeignKey(
                        name: "FK_PratiteljiIzvodjaca_Korisnici_KorisnikId",
                        column: x => x.KorisnikId,
                        principalTable: "Korisnici",
                        principalColumn: "Id",
                        onDelete: ReferentialAction.Cascade);
                });

            migrationBuilder.CreateTable(
                name: "Vijesti",
                columns: table => new
                {
                    Id = table.Column<int>(type: "int", nullable: false)
                        .Annotation("SqlServer:Identity", "1, 1"),
                    Naslov = table.Column<string>(type: "nvarchar(max)", nullable: false),
                    KratakOpis = table.Column<string>(type: "nvarchar(max)", nullable: true),
                    Sadrzaj = table.Column<string>(type: "nvarchar(max)", nullable: true),
                    FeaturedSlika = table.Column<string>(type: "nvarchar(max)", nullable: true),
                    Status = table.Column<string>(type: "nvarchar(max)", nullable: false),
                    DatumObjave = table.Column<DateTime>(type: "datetime2", nullable: false),
                    AutorId = table.Column<int>(type: "int", nullable: false)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_Vijesti", x => x.Id);
                    table.ForeignKey(
                        name: "FK_Vijesti_Korisnici_AutorId",
                        column: x => x.AutorId,
                        principalTable: "Korisnici",
                        principalColumn: "Id",
                        onDelete: ReferentialAction.Restrict);
                });

            migrationBuilder.CreateTable(
                name: "KorisniciUloge",
                columns: table => new
                {
                    KorisnikId = table.Column<int>(type: "int", nullable: false),
                    UlogaId = table.Column<int>(type: "int", nullable: false),
                    DatumDodjele = table.Column<DateTime>(type: "datetime2", nullable: false)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_KorisniciUloge", x => new { x.KorisnikId, x.UlogaId });
                    table.ForeignKey(
                        name: "FK_KorisniciUloge_Korisnici_KorisnikId",
                        column: x => x.KorisnikId,
                        principalTable: "Korisnici",
                        principalColumn: "Id",
                        onDelete: ReferentialAction.Cascade);
                    table.ForeignKey(
                        name: "FK_KorisniciUloge_Uloge_UlogaId",
                        column: x => x.UlogaId,
                        principalTable: "Uloge",
                        principalColumn: "Id",
                        onDelete: ReferentialAction.Cascade);
                });

            migrationBuilder.CreateTable(
                name: "Dogadjaji",
                columns: table => new
                {
                    Id = table.Column<int>(type: "int", nullable: false)
                        .Annotation("SqlServer:Identity", "1, 1"),
                    Naziv = table.Column<string>(type: "nvarchar(max)", nullable: false),
                    KratakOpis = table.Column<string>(type: "nvarchar(max)", nullable: true),
                    Opis = table.Column<string>(type: "nvarchar(max)", nullable: true),
                    Datum = table.Column<DateTime>(type: "datetime2", nullable: false),
                    Vrijeme = table.Column<TimeSpan>(type: "time", nullable: false),
                    Trajanje = table.Column<int>(type: "int", nullable: true),
                    PosterPath = table.Column<string>(type: "nvarchar(max)", nullable: true),
                    GalerijaUrls = table.Column<string>(type: "nvarchar(max)", nullable: true),
                    MjestoId = table.Column<int>(type: "int", nullable: false),
                    OrganizatorId = table.Column<int>(type: "int", nullable: false),
                    Status = table.Column<string>(type: "nvarchar(max)", nullable: false),
                    MinCijena = table.Column<decimal>(type: "decimal(18,2)", nullable: true),
                    MaxCijena = table.Column<decimal>(type: "decimal(18,2)", nullable: true),
                    BrojProdanihKarata = table.Column<int>(type: "int", nullable: false),
                    ProsjecnaOcjena = table.Column<decimal>(type: "decimal(3,2)", nullable: false),
                    BrojOcjena = table.Column<int>(type: "int", nullable: false),
                    BrojPregleda = table.Column<int>(type: "int", nullable: false),
                    DatumKreiranja = table.Column<DateTime>(type: "datetime2", nullable: false),
                    IsFeatured = table.Column<bool>(type: "bit", nullable: false)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_Dogadjaji", x => x.Id);
                    table.ForeignKey(
                        name: "FK_Dogadjaji_Mjesta_MjestoId",
                        column: x => x.MjestoId,
                        principalTable: "Mjesta",
                        principalColumn: "Id",
                        onDelete: ReferentialAction.Restrict);
                    table.ForeignKey(
                        name: "FK_Dogadjaji_Organizatori_OrganizatorId",
                        column: x => x.OrganizatorId,
                        principalTable: "Organizatori",
                        principalColumn: "Id",
                        onDelete: ReferentialAction.Restrict);
                });

            migrationBuilder.CreateTable(
                name: "PratiteljiOrganizatora",
                columns: table => new
                {
                    Id = table.Column<int>(type: "int", nullable: false)
                        .Annotation("SqlServer:Identity", "1, 1"),
                    KorisnikId = table.Column<int>(type: "int", nullable: false),
                    OrganizatorId = table.Column<int>(type: "int", nullable: false),
                    DatumPracenja = table.Column<DateTime>(type: "datetime2", nullable: false)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_PratiteljiOrganizatora", x => x.Id);
                    table.ForeignKey(
                        name: "FK_PratiteljiOrganizatora_Korisnici_KorisnikId",
                        column: x => x.KorisnikId,
                        principalTable: "Korisnici",
                        principalColumn: "Id",
                        onDelete: ReferentialAction.Cascade);
                    table.ForeignKey(
                        name: "FK_PratiteljiOrganizatora_Organizatori_OrganizatorId",
                        column: x => x.OrganizatorId,
                        principalTable: "Organizatori",
                        principalColumn: "Id",
                        onDelete: ReferentialAction.Cascade);
                });

            migrationBuilder.CreateTable(
                name: "DogadjajiIzvodjaci",
                columns: table => new
                {
                    DogadjajId = table.Column<int>(type: "int", nullable: false),
                    IzvodjacId = table.Column<int>(type: "int", nullable: false),
                    Scena = table.Column<string>(type: "nvarchar(max)", nullable: true),
                    VrijemeNastupa = table.Column<TimeSpan>(type: "time", nullable: true),
                    VrijemeZavrsetka = table.Column<TimeSpan>(type: "time", nullable: true)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_DogadjajiIzvodjaci", x => new { x.DogadjajId, x.IzvodjacId });
                    table.ForeignKey(
                        name: "FK_DogadjajiIzvodjaci_Dogadjaji_DogadjajId",
                        column: x => x.DogadjajId,
                        principalTable: "Dogadjaji",
                        principalColumn: "Id",
                        onDelete: ReferentialAction.Cascade);
                    table.ForeignKey(
                        name: "FK_DogadjajiIzvodjaci_Izvodjaci_IzvodjacId",
                        column: x => x.IzvodjacId,
                        principalTable: "Izvodjaci",
                        principalColumn: "Id",
                        onDelete: ReferentialAction.Cascade);
                });

            migrationBuilder.CreateTable(
                name: "DogadjajiKategorije",
                columns: table => new
                {
                    DogadjajId = table.Column<int>(type: "int", nullable: false),
                    KategorijaId = table.Column<int>(type: "int", nullable: false)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_DogadjajiKategorije", x => new { x.DogadjajId, x.KategorijaId });
                    table.ForeignKey(
                        name: "FK_DogadjajiKategorije_Dogadjaji_DogadjajId",
                        column: x => x.DogadjajId,
                        principalTable: "Dogadjaji",
                        principalColumn: "Id",
                        onDelete: ReferentialAction.Cascade);
                    table.ForeignKey(
                        name: "FK_DogadjajiKategorije_Kategorije_KategorijaId",
                        column: x => x.KategorijaId,
                        principalTable: "Kategorije",
                        principalColumn: "Id",
                        onDelete: ReferentialAction.Cascade);
                });

            migrationBuilder.CreateTable(
                name: "Recenzije",
                columns: table => new
                {
                    Id = table.Column<int>(type: "int", nullable: false)
                        .Annotation("SqlServer:Identity", "1, 1"),
                    KorisnikId = table.Column<int>(type: "int", nullable: false),
                    DogadjajId = table.Column<int>(type: "int", nullable: false),
                    Ocjena = table.Column<int>(type: "int", nullable: false),
                    Tekst = table.Column<string>(type: "nvarchar(max)", nullable: true),
                    FotografijeUrls = table.Column<string>(type: "nvarchar(max)", nullable: true),
                    Preporucuje = table.Column<bool>(type: "bit", nullable: false),
                    DatumKreiranja = table.Column<DateTime>(type: "datetime2", nullable: false),
                    BrojLajkova = table.Column<int>(type: "int", nullable: false),
                    BrojKomentara = table.Column<int>(type: "int", nullable: false),
                    IsHidden = table.Column<bool>(type: "bit", nullable: false)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_Recenzije", x => x.Id);
                    table.ForeignKey(
                        name: "FK_Recenzije_Dogadjaji_DogadjajId",
                        column: x => x.DogadjajId,
                        principalTable: "Dogadjaji",
                        principalColumn: "Id",
                        onDelete: ReferentialAction.Cascade);
                    table.ForeignKey(
                        name: "FK_Recenzije_Korisnici_KorisnikId",
                        column: x => x.KorisnikId,
                        principalTable: "Korisnici",
                        principalColumn: "Id",
                        onDelete: ReferentialAction.Restrict);
                });

            migrationBuilder.CreateTable(
                name: "TipoviKarata",
                columns: table => new
                {
                    Id = table.Column<int>(type: "int", nullable: false)
                        .Annotation("SqlServer:Identity", "1, 1"),
                    DogadjajId = table.Column<int>(type: "int", nullable: false),
                    Naziv = table.Column<string>(type: "nvarchar(max)", nullable: false),
                    Opis = table.Column<string>(type: "nvarchar(max)", nullable: true),
                    Cijena = table.Column<decimal>(type: "decimal(18,2)", nullable: false),
                    UkupnoKarata = table.Column<int>(type: "int", nullable: false),
                    ProdanoKarata = table.Column<int>(type: "int", nullable: false),
                    Boja = table.Column<string>(type: "nvarchar(max)", nullable: true)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_TipoviKarata", x => x.Id);
                    table.ForeignKey(
                        name: "FK_TipoviKarata_Dogadjaji_DogadjajId",
                        column: x => x.DogadjajId,
                        principalTable: "Dogadjaji",
                        principalColumn: "Id",
                        onDelete: ReferentialAction.Cascade);
                });

            migrationBuilder.CreateTable(
                name: "Prijave",
                columns: table => new
                {
                    Id = table.Column<int>(type: "int", nullable: false)
                        .Annotation("SqlServer:Identity", "1, 1"),
                    PrijavioId = table.Column<int>(type: "int", nullable: false),
                    RecenzijaId = table.Column<int>(type: "int", nullable: false),
                    Razlog = table.Column<string>(type: "nvarchar(max)", nullable: false),
                    Opis = table.Column<string>(type: "nvarchar(max)", nullable: true),
                    Status = table.Column<string>(type: "nvarchar(max)", nullable: false),
                    DatumPrijave = table.Column<DateTime>(type: "datetime2", nullable: false),
                    ObradioId = table.Column<int>(type: "int", nullable: true),
                    DatumObrade = table.Column<DateTime>(type: "datetime2", nullable: true)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_Prijave", x => x.Id);
                    table.ForeignKey(
                        name: "FK_Prijave_Korisnici_ObradioId",
                        column: x => x.ObradioId,
                        principalTable: "Korisnici",
                        principalColumn: "Id",
                        onDelete: ReferentialAction.Restrict);
                    table.ForeignKey(
                        name: "FK_Prijave_Korisnici_PrijavioId",
                        column: x => x.PrijavioId,
                        principalTable: "Korisnici",
                        principalColumn: "Id",
                        onDelete: ReferentialAction.Restrict);
                    table.ForeignKey(
                        name: "FK_Prijave_Recenzije_RecenzijaId",
                        column: x => x.RecenzijaId,
                        principalTable: "Recenzije",
                        principalColumn: "Id",
                        onDelete: ReferentialAction.Cascade);
                });

            migrationBuilder.CreateTable(
                name: "NarudzbeStavke",
                columns: table => new
                {
                    Id = table.Column<int>(type: "int", nullable: false)
                        .Annotation("SqlServer:Identity", "1, 1"),
                    NarudzbaId = table.Column<int>(type: "int", nullable: false),
                    TipKarteId = table.Column<int>(type: "int", nullable: false),
                    Kolicina = table.Column<int>(type: "int", nullable: false),
                    CijenaPoKomadu = table.Column<decimal>(type: "decimal(18,2)", nullable: false),
                    Ukupno = table.Column<decimal>(type: "decimal(18,2)", nullable: false)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_NarudzbeStavke", x => x.Id);
                    table.ForeignKey(
                        name: "FK_NarudzbeStavke_Narudzbe_NarudzbaId",
                        column: x => x.NarudzbaId,
                        principalTable: "Narudzbe",
                        principalColumn: "Id",
                        onDelete: ReferentialAction.Cascade);
                    table.ForeignKey(
                        name: "FK_NarudzbeStavke_TipoviKarata_TipKarteId",
                        column: x => x.TipKarteId,
                        principalTable: "TipoviKarata",
                        principalColumn: "Id",
                        onDelete: ReferentialAction.Restrict);
                });

            migrationBuilder.CreateTable(
                name: "Karte",
                columns: table => new
                {
                    Id = table.Column<int>(type: "int", nullable: false)
                        .Annotation("SqlServer:Identity", "1, 1"),
                    NarudzbaStavkaId = table.Column<int>(type: "int", nullable: false),
                    QRKod = table.Column<string>(type: "nvarchar(450)", nullable: false),
                    IsKoristena = table.Column<bool>(type: "bit", nullable: false),
                    DatumKoristenja = table.Column<DateTime>(type: "datetime2", nullable: true)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_Karte", x => x.Id);
                    table.ForeignKey(
                        name: "FK_Karte_NarudzbeStavke_NarudzbaStavkaId",
                        column: x => x.NarudzbaStavkaId,
                        principalTable: "NarudzbeStavke",
                        principalColumn: "Id",
                        onDelete: ReferentialAction.Cascade);
                });

            migrationBuilder.InsertData(
                table: "Kategorije",
                columns: new[] { "Id", "Ikona", "Naziv", "ParentId" },
                values: new object[,]
                {
                    { 1, "music_note", "Koncerti", null },
                    { 2, "sports_soccer", "Sport", null },
                    { 3, "theater_comedy", "Pozorište", null },
                    { 4, "festival", "Festivali", null },
                    { 5, "sentiment_very_satisfied", "Komedija", null },
                    { 6, "groups", "Konferencije", null }
                });

            migrationBuilder.InsertData(
                table: "Uloge",
                columns: new[] { "Id", "Naziv", "Opis" },
                values: new object[,]
                {
                    { 1, "Administrator", "Administrator sistema" },
                    { 2, "Korisnik", "Registrovani korisnik" },
                    { 3, "Organizator", "Organizator događaja" }
                });

            migrationBuilder.InsertData(
                table: "Kategorije",
                columns: new[] { "Id", "Ikona", "Naziv", "ParentId" },
                values: new object[,]
                {
                    { 7, "music_note", "Pop/Rock", 1 },
                    { 8, "music_note", "Folk", 1 },
                    { 9, "music_note", "Hip-Hop/Rap", 1 },
                    { 10, "music_note", "Elektronska muzika", 1 },
                    { 11, "music_note", "Jazz/Blues", 1 },
                    { 12, "sports_soccer", "Fudbal", 2 },
                    { 13, "sports_basketball", "Košarka", 2 },
                    { 14, "sports_tennis", "Tenis", 2 }
                });

            migrationBuilder.CreateIndex(
                name: "IX_Dogadjaji_MjestoId",
                table: "Dogadjaji",
                column: "MjestoId");

            migrationBuilder.CreateIndex(
                name: "IX_Dogadjaji_OrganizatorId",
                table: "Dogadjaji",
                column: "OrganizatorId");

            migrationBuilder.CreateIndex(
                name: "IX_DogadjajiIzvodjaci_IzvodjacId",
                table: "DogadjajiIzvodjaci",
                column: "IzvodjacId");

            migrationBuilder.CreateIndex(
                name: "IX_DogadjajiKategorije_KategorijaId",
                table: "DogadjajiKategorije",
                column: "KategorijaId");

            migrationBuilder.CreateIndex(
                name: "IX_Karte_NarudzbaStavkaId",
                table: "Karte",
                column: "NarudzbaStavkaId");

            migrationBuilder.CreateIndex(
                name: "IX_Karte_QRKod",
                table: "Karte",
                column: "QRKod",
                unique: true);

            migrationBuilder.CreateIndex(
                name: "IX_Kategorije_ParentId",
                table: "Kategorije",
                column: "ParentId");

            migrationBuilder.CreateIndex(
                name: "IX_Korisnici_Email",
                table: "Korisnici",
                column: "Email",
                unique: true);

            migrationBuilder.CreateIndex(
                name: "IX_Korisnici_KorisnickoIme",
                table: "Korisnici",
                column: "KorisnickoIme",
                unique: true);

            migrationBuilder.CreateIndex(
                name: "IX_KorisniciUloge_UlogaId",
                table: "KorisniciUloge",
                column: "UlogaId");

            migrationBuilder.CreateIndex(
                name: "IX_Narudzbe_BrojNarudzbe",
                table: "Narudzbe",
                column: "BrojNarudzbe",
                unique: true);

            migrationBuilder.CreateIndex(
                name: "IX_Narudzbe_KorisnikId",
                table: "Narudzbe",
                column: "KorisnikId");

            migrationBuilder.CreateIndex(
                name: "IX_NarudzbeStavke_NarudzbaId",
                table: "NarudzbeStavke",
                column: "NarudzbaId");

            migrationBuilder.CreateIndex(
                name: "IX_NarudzbeStavke_TipKarteId",
                table: "NarudzbeStavke",
                column: "TipKarteId");

            migrationBuilder.CreateIndex(
                name: "IX_Obavijesti_PrimateljId",
                table: "Obavijesti",
                column: "PrimateljId");

            migrationBuilder.CreateIndex(
                name: "IX_Organizatori_KorisnikId",
                table: "Organizatori",
                column: "KorisnikId");

            migrationBuilder.CreateIndex(
                name: "IX_Pratitelji_KorisnikId_PratiteljId",
                table: "Pratitelji",
                columns: new[] { "KorisnikId", "PratiteljId" },
                unique: true);

            migrationBuilder.CreateIndex(
                name: "IX_Pratitelji_PratiteljId",
                table: "Pratitelji",
                column: "PratiteljId");

            migrationBuilder.CreateIndex(
                name: "IX_PratiteljiIzvodjaca_IzvodjacId",
                table: "PratiteljiIzvodjaca",
                column: "IzvodjacId");

            migrationBuilder.CreateIndex(
                name: "IX_PratiteljiIzvodjaca_KorisnikId_IzvodjacId",
                table: "PratiteljiIzvodjaca",
                columns: new[] { "KorisnikId", "IzvodjacId" },
                unique: true);

            migrationBuilder.CreateIndex(
                name: "IX_PratiteljiOrganizatora_KorisnikId_OrganizatorId",
                table: "PratiteljiOrganizatora",
                columns: new[] { "KorisnikId", "OrganizatorId" },
                unique: true);

            migrationBuilder.CreateIndex(
                name: "IX_PratiteljiOrganizatora_OrganizatorId",
                table: "PratiteljiOrganizatora",
                column: "OrganizatorId");

            migrationBuilder.CreateIndex(
                name: "IX_Prijave_ObradioId",
                table: "Prijave",
                column: "ObradioId");

            migrationBuilder.CreateIndex(
                name: "IX_Prijave_PrijavioId",
                table: "Prijave",
                column: "PrijavioId");

            migrationBuilder.CreateIndex(
                name: "IX_Prijave_RecenzijaId",
                table: "Prijave",
                column: "RecenzijaId");

            migrationBuilder.CreateIndex(
                name: "IX_Recenzije_DogadjajId",
                table: "Recenzije",
                column: "DogadjajId");

            migrationBuilder.CreateIndex(
                name: "IX_Recenzije_KorisnikId_DogadjajId",
                table: "Recenzije",
                columns: new[] { "KorisnikId", "DogadjajId" },
                unique: true);

            migrationBuilder.CreateIndex(
                name: "IX_TipoviKarata_DogadjajId",
                table: "TipoviKarata",
                column: "DogadjajId");

            migrationBuilder.CreateIndex(
                name: "IX_Vijesti_AutorId",
                table: "Vijesti",
                column: "AutorId");
        }

        /// <inheritdoc />
        protected override void Down(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DropTable(
                name: "DogadjajiIzvodjaci");

            migrationBuilder.DropTable(
                name: "DogadjajiKategorije");

            migrationBuilder.DropTable(
                name: "Karte");

            migrationBuilder.DropTable(
                name: "KorisniciUloge");

            migrationBuilder.DropTable(
                name: "Obavijesti");

            migrationBuilder.DropTable(
                name: "Pratitelji");

            migrationBuilder.DropTable(
                name: "PratiteljiIzvodjaca");

            migrationBuilder.DropTable(
                name: "PratiteljiOrganizatora");

            migrationBuilder.DropTable(
                name: "Prijave");

            migrationBuilder.DropTable(
                name: "Vijesti");

            migrationBuilder.DropTable(
                name: "Kategorije");

            migrationBuilder.DropTable(
                name: "NarudzbeStavke");

            migrationBuilder.DropTable(
                name: "Uloge");

            migrationBuilder.DropTable(
                name: "Izvodjaci");

            migrationBuilder.DropTable(
                name: "Recenzije");

            migrationBuilder.DropTable(
                name: "Narudzbe");

            migrationBuilder.DropTable(
                name: "TipoviKarata");

            migrationBuilder.DropTable(
                name: "Dogadjaji");

            migrationBuilder.DropTable(
                name: "Mjesta");

            migrationBuilder.DropTable(
                name: "Organizatori");

            migrationBuilder.DropTable(
                name: "Korisnici");
        }
    }
}
