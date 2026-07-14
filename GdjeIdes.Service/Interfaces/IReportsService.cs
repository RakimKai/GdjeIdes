using GdjeIdes.Model.DTOs.Reports;
using GdjeIdes.Model.SearchObjects;

namespace GdjeIdes.Service.Interfaces;

public interface IReportsService
{
    Task<DashboardDTO> GetDashboardAsync();
    Task<ProdajaReportDTO> GetProdajaAsync(ReportPeriodSearchObject period);
    Task<KorisniciReportDTO> GetKorisniciAsync();
    Task<DogadjajiReportDTO> GetDogadjajiAsync();
}

public interface IPdfReportService
{
    byte[] GenerateProdajaPdf(ProdajaReportDTO report);
    byte[] GenerateDashboardPdf(DashboardDTO dashboard);
    byte[] GenerateKartaPdf(int kartaId);
}

public interface ICsvReportService
{
    byte[] ExportProdaja(ProdajaReportDTO report);
    byte[] ExportKorisnici(KorisniciReportDTO report);
    byte[] ExportDogadjaji(DogadjajiReportDTO report);
}
