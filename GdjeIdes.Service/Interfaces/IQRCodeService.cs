namespace GdjeIdes.Service.Interfaces;

public interface IQRCodeService
{
    string GenerirajKod();
    byte[] GenerirajSliku(string kod);
    string GenerirajSlikuBase64(string kod);
}
