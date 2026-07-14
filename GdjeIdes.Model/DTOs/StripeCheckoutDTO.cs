namespace GdjeIdes.Model.DTOs;

public class StripeCheckoutSessionDTO
{
    public string SessionId { get; set; } = null!;
    public string Url { get; set; } = null!;
    public int NarudzbaId { get; set; }
    public string BrojNarudzbe { get; set; } = null!;
}

public class StripeSessionStatusDTO
{
    public string SessionId { get; set; } = null!;
    public string PaymentStatus { get; set; } = null!;
    public string Status { get; set; } = null!;
    public int? NarudzbaId { get; set; }
}
