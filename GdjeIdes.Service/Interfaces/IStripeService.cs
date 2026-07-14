using GdjeIdes.Model.DTOs;
using GdjeIdes.Model.Requests;

namespace GdjeIdes.Service.Interfaces;

public interface IStripeService
{
    Task<StripeCheckoutSessionDTO> CreateCheckoutSessionAsync(int korisnikId, CheckoutSessionRequest request);
    Task<StripeSessionStatusDTO> GetSessionStatusAsync(string sessionId);
    Task HandleWebhookAsync(string payload, string signature);
}
