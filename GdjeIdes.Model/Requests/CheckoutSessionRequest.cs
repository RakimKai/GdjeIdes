using System.ComponentModel.DataAnnotations;

namespace GdjeIdes.Model.Requests;

public class CheckoutSessionRequest
{
    [Required]
    public int NarudzbaId { get; set; }

    public string? SuccessUrl { get; set; }
    public string? CancelUrl { get; set; }
}
