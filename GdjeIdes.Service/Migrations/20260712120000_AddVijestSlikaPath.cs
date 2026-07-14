using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

namespace GdjeIdes.Service.Migrations
{
    /// <inheritdoc />
    public partial class AddVijestSlikaPath : Migration
    {
        /// <inheritdoc />
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.AddColumn<string>(
                name: "SlikaPath",
                table: "Vijesti",
                type: "nvarchar(500)",
                maxLength: 500,
                nullable: true);
        }

        /// <inheritdoc />
        protected override void Down(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DropColumn(
                name: "SlikaPath",
                table: "Vijesti");
        }
    }
}
