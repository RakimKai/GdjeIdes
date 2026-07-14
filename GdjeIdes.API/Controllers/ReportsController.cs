using GdjeIdes.Model.DTOs.Reports;
using GdjeIdes.Model.SearchObjects;
using GdjeIdes.Service.Interfaces;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace GdjeIdes.API.Controllers;

[ApiController]
[Route("api/[controller]")]
[Authorize(Roles = "Administrator")]
public class ReportsController : ControllerBase
{
    private readonly IReportsService _reports;
    private readonly IPdfReportService _pdf;
    private readonly ICsvReportService _csv;

    public ReportsController(IReportsService reports, IPdfReportService pdf, ICsvReportService csv)
    {
        _reports = reports;
        _pdf = pdf;
        _csv = csv;
    }

    [HttpGet("dashboard")]
    public async Task<ActionResult<DashboardDTO>> Dashboard()
        => Ok(await _reports.GetDashboardAsync());

    [HttpGet("prodaja")]
    public async Task<ActionResult<ProdajaReportDTO>> Prodaja([FromQuery] ReportPeriodSearchObject period)
        => Ok(await _reports.GetProdajaAsync(period));

    [HttpGet("korisnici")]
    public async Task<ActionResult<KorisniciReportDTO>> Korisnici()
        => Ok(await _reports.GetKorisniciAsync());

    [HttpGet("dogadjaji")]
    public async Task<ActionResult<DogadjajiReportDTO>> Dogadjaji()
        => Ok(await _reports.GetDogadjajiAsync());

    [HttpGet("export/pdf/dashboard")]
    public async Task<IActionResult> ExportDashboardPdf()
    {
        var pdf = _pdf.GenerateDashboardPdf(await _reports.GetDashboardAsync());
        return File(pdf, "application/pdf", $"dashboard-{DateTime.UtcNow:yyyyMMdd}.pdf");
    }

    [HttpGet("export/pdf/prodaja")]
    public async Task<IActionResult> ExportProdajaPdf([FromQuery] ReportPeriodSearchObject period)
    {
        var pdf = _pdf.GenerateProdajaPdf(await _reports.GetProdajaAsync(period));
        return File(pdf, "application/pdf", $"prodaja-{DateTime.UtcNow:yyyyMMdd}.pdf");
    }

    [HttpGet("export/csv/prodaja")]
    public async Task<IActionResult> ExportProdajaCsv([FromQuery] ReportPeriodSearchObject period)
    {
        var csv = _csv.ExportProdaja(await _reports.GetProdajaAsync(period));
        return File(csv, "text/csv", $"prodaja-{DateTime.UtcNow:yyyyMMdd}.csv");
    }

    [HttpGet("export/csv/korisnici")]
    public async Task<IActionResult> ExportKorisniciCsv()
    {
        var csv = _csv.ExportKorisnici(await _reports.GetKorisniciAsync());
        return File(csv, "text/csv", $"korisnici-{DateTime.UtcNow:yyyyMMdd}.csv");
    }

    [HttpGet("export/csv/dogadjaji")]
    public async Task<IActionResult> ExportDogadjajiCsv()
    {
        var csv = _csv.ExportDogadjaji(await _reports.GetDogadjajiAsync());
        return File(csv, "text/csv", $"dogadjaji-{DateTime.UtcNow:yyyyMMdd}.csv");
    }

    [HttpGet("karta/{kartaId}/pdf")]
    [Authorize]
    public IActionResult KartaPdf(int kartaId)
    {
        var pdf = _pdf.GenerateKartaPdf(kartaId);
        return File(pdf, "application/pdf", $"karta-{kartaId}.pdf");
    }
}
