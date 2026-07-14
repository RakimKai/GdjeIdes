using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

namespace GdjeIdes.Service.Migrations
{
    /// <inheritdoc />
    public partial class ExpandVijestSlikaPath : Migration
    {
        /// <inheritdoc />
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            // Idempotent: samo alteruj ako kolona postoji i nije već nvarchar(max)
            migrationBuilder.Sql(@"
IF EXISTS (
    SELECT 1 FROM sys.columns c
    INNER JOIN sys.tables t ON c.object_id = t.object_id
    WHERE t.name = 'Vijesti' AND c.name = 'SlikaPath' AND c.max_length <> -1
)
BEGIN
    ALTER TABLE [Vijesti] ALTER COLUMN [SlikaPath] nvarchar(max) NULL;
END
");
        }

        /// <inheritdoc />
        protected override void Down(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.Sql(@"
IF EXISTS (
    SELECT 1 FROM sys.columns c
    INNER JOIN sys.tables t ON c.object_id = t.object_id
    WHERE t.name = 'Vijesti' AND c.name = 'SlikaPath' AND c.max_length = -1
)
BEGIN
    ALTER TABLE [Vijesti] ALTER COLUMN [SlikaPath] nvarchar(500) NULL;
END
");
        }
    }
}
