using System;
using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

#pragma warning disable CA1814 // Prefer jagged arrays over multidimensional

namespace GdjeIdes.Service.Migrations
{
    /// <inheritdoc />
    public partial class AddTestUsers : Migration
    {
        /// <inheritdoc />
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.InsertData(
                table: "Korisnici",
                columns: new[] { "Id", "DatumRegistracije", "Email", "Ime", "IsDeleted", "IsPremium", "KorisnickoIme", "Lokacija", "LozinkaHash", "LozinkaSalt", "Prezime", "Slika", "StripeCustomerId", "Telefon" },
                values: new object[,]
                {
                    { 1, new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Unspecified), "desktop@gdjeides.ba", "Admin", false, true, "desktop", "Sarajevo", "6ZPPyrvqxR8dFbwT5fy6B0v8H+1M+4Wj8D9nRp7VRdM=", "dGVzdHNhbHQxMjM0NTY=", "User", null, null, null },
                    { 2, new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Unspecified), "mobile@gdjeides.ba", "Mobile", false, false, "mobile", "Mostar", "6ZPPyrvqxR8dFbwT5fy6B0v8H+1M+4Wj8D9nRp7VRdM=", "dGVzdHNhbHQxMjM0NTY=", "User", null, null, null },
                    { 3, new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Unspecified), "organizator@gdjeides.ba", "Organizator", false, true, "organizator", "Banja Luka", "6ZPPyrvqxR8dFbwT5fy6B0v8H+1M+4Wj8D9nRp7VRdM=", "dGVzdHNhbHQxMjM0NTY=", "User", null, null, null }
                });

            migrationBuilder.InsertData(
                table: "KorisniciUloge",
                columns: new[] { "KorisnikId", "UlogaId", "DatumDodjele" },
                values: new object[,]
                {
                    { 1, 1, new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Unspecified) },
                    { 2, 2, new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Unspecified) },
                    { 3, 3, new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Unspecified) }
                });
        }

        /// <inheritdoc />
        protected override void Down(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DeleteData(
                table: "KorisniciUloge",
                keyColumns: new[] { "KorisnikId", "UlogaId" },
                keyValues: new object[] { 1, 1 });

            migrationBuilder.DeleteData(
                table: "KorisniciUloge",
                keyColumns: new[] { "KorisnikId", "UlogaId" },
                keyValues: new object[] { 2, 2 });

            migrationBuilder.DeleteData(
                table: "KorisniciUloge",
                keyColumns: new[] { "KorisnikId", "UlogaId" },
                keyValues: new object[] { 3, 3 });

            migrationBuilder.DeleteData(
                table: "Korisnici",
                keyColumn: "Id",
                keyValue: 1);

            migrationBuilder.DeleteData(
                table: "Korisnici",
                keyColumn: "Id",
                keyValue: 2);

            migrationBuilder.DeleteData(
                table: "Korisnici",
                keyColumn: "Id",
                keyValue: 3);
        }
    }
}
