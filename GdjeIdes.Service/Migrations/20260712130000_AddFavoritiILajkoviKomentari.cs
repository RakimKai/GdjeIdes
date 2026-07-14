using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

namespace GdjeIdes.Service.Migrations
{
    /// <inheritdoc />
    public partial class AddFavoritiILajkoviKomentari : Migration
    {
        /// <inheritdoc />
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            // Favoriti
            migrationBuilder.Sql(@"
IF NOT EXISTS (SELECT * FROM sys.tables WHERE name = 'Favoriti')
BEGIN
    CREATE TABLE [Favoriti] (
        [Id] int NOT NULL IDENTITY,
        [KorisnikId] int NOT NULL,
        [DogadjajId] int NOT NULL,
        [DatumDodavanja] datetime2 NOT NULL,
        CONSTRAINT [PK_Favoriti] PRIMARY KEY ([Id]),
        CONSTRAINT [FK_Favoriti_Korisnici_KorisnikId] FOREIGN KEY ([KorisnikId]) REFERENCES [Korisnici] ([Id]) ON DELETE CASCADE,
        CONSTRAINT [FK_Favoriti_Dogadjaji_DogadjajId] FOREIGN KEY ([DogadjajId]) REFERENCES [Dogadjaji] ([Id]) ON DELETE CASCADE
    );
    CREATE INDEX [IX_Favoriti_DogadjajId] ON [Favoriti] ([DogadjajId]);
    CREATE UNIQUE INDEX [IX_Favoriti_KorisnikId_DogadjajId] ON [Favoriti] ([KorisnikId], [DogadjajId]);
END
");

            // RecenzijeLajkovi
            migrationBuilder.Sql(@"
IF NOT EXISTS (SELECT * FROM sys.tables WHERE name = 'RecenzijeLajkovi')
BEGIN
    CREATE TABLE [RecenzijeLajkovi] (
        [Id] int NOT NULL IDENTITY,
        [RecenzijaId] int NOT NULL,
        [KorisnikId] int NOT NULL,
        [DatumLajkovanja] datetime2 NOT NULL,
        CONSTRAINT [PK_RecenzijeLajkovi] PRIMARY KEY ([Id]),
        CONSTRAINT [FK_RecenzijeLajkovi_Recenzije_RecenzijaId] FOREIGN KEY ([RecenzijaId]) REFERENCES [Recenzije] ([Id]) ON DELETE CASCADE,
        CONSTRAINT [FK_RecenzijeLajkovi_Korisnici_KorisnikId] FOREIGN KEY ([KorisnikId]) REFERENCES [Korisnici] ([Id]) ON DELETE NO ACTION
    );
    CREATE INDEX [IX_RecenzijeLajkovi_KorisnikId] ON [RecenzijeLajkovi] ([KorisnikId]);
    CREATE UNIQUE INDEX [IX_RecenzijeLajkovi_RecenzijaId_KorisnikId] ON [RecenzijeLajkovi] ([RecenzijaId], [KorisnikId]);
END
");

            // RecenzijeKomentari
            migrationBuilder.Sql(@"
IF NOT EXISTS (SELECT * FROM sys.tables WHERE name = 'RecenzijeKomentari')
BEGIN
    CREATE TABLE [RecenzijeKomentari] (
        [Id] int NOT NULL IDENTITY,
        [RecenzijaId] int NOT NULL,
        [KorisnikId] int NOT NULL,
        [Tekst] nvarchar(1000) NOT NULL,
        [DatumKreiranja] datetime2 NOT NULL,
        CONSTRAINT [PK_RecenzijeKomentari] PRIMARY KEY ([Id]),
        CONSTRAINT [FK_RecenzijeKomentari_Recenzije_RecenzijaId] FOREIGN KEY ([RecenzijaId]) REFERENCES [Recenzije] ([Id]) ON DELETE CASCADE,
        CONSTRAINT [FK_RecenzijeKomentari_Korisnici_KorisnikId] FOREIGN KEY ([KorisnikId]) REFERENCES [Korisnici] ([Id]) ON DELETE NO ACTION
    );
    CREATE INDEX [IX_RecenzijeKomentari_RecenzijaId] ON [RecenzijeKomentari] ([RecenzijaId]);
    CREATE INDEX [IX_RecenzijeKomentari_KorisnikId] ON [RecenzijeKomentari] ([KorisnikId]);
END
");
        }

        /// <inheritdoc />
        protected override void Down(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.Sql("DROP TABLE IF EXISTS [RecenzijeKomentari];");
            migrationBuilder.Sql("DROP TABLE IF EXISTS [RecenzijeLajkovi];");
            migrationBuilder.Sql("DROP TABLE IF EXISTS [Favoriti];");
        }
    }
}
