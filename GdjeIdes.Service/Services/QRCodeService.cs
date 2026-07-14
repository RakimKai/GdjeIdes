using GdjeIdes.Service.Interfaces;
using QRCoder;

namespace GdjeIdes.Service.Services;

public class QRCodeService : IQRCodeService
{
    public string GenerirajKod()
    {
        var guidPart = Guid.NewGuid().ToString("N").Substring(0, 12).ToUpper();
        return $"GIE-{DateTime.UtcNow.Year}-{guidPart}";
    }

    public byte[] GenerirajSliku(string kod)
    {
        using var generator = new QRCodeGenerator();
        using var data = generator.CreateQrCode(kod, QRCodeGenerator.ECCLevel.Q);
        using var qr = new PngByteQRCode(data);
        return qr.GetGraphic(20);
    }

    public string GenerirajSlikuBase64(string kod)
    {
        return Convert.ToBase64String(GenerirajSliku(kod));
    }
}
