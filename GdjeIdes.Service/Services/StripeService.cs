using GdjeIdes.Model.DTOs;
using GdjeIdes.Model.Exceptions;
using GdjeIdes.Model.Requests;
using GdjeIdes.Service.Database;
using GdjeIdes.Service.Interfaces;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Configuration;
using Stripe;
using Stripe.Checkout;

namespace GdjeIdes.Service.Services;

public class StripeService : IStripeService
{
    private readonly GdjeIdesContext _context;
    private readonly INarudzbeService _narudzbeService;
    private readonly IConfiguration _configuration;
    private readonly string _webhookSecret;

    public StripeService(GdjeIdesContext context, INarudzbeService narudzbeService, IConfiguration configuration)
    {
        _context = context;
        _narudzbeService = narudzbeService;
        _configuration = configuration;

        StripeConfiguration.ApiKey = configuration["Stripe:SecretKey"];
        _webhookSecret = configuration["Stripe:WebhookSecret"] ?? string.Empty;
    }

    public async Task<StripeCheckoutSessionDTO> CreateCheckoutSessionAsync(int korisnikId, CheckoutSessionRequest request)
    {
        var narudzba = await _context.Narudzbe
            .Include(n => n.Stavke).ThenInclude(s => s.TipKarte).ThenInclude(t => t.Dogadjaj)
            .FirstOrDefaultAsync(n => n.Id == request.NarudzbaId)
            ?? throw new UserException("Narudžba nije pronađena");

        if (narudzba.KorisnikId != korisnikId)
            throw new UserException("Narudžba ne pripada ovom korisniku");

        if (narudzba.Status != "Pending")
            throw new UserException($"Narudžba nije u stanju za plaćanje (status: {narudzba.Status})");

        var lineItems = narudzba.Stavke.Select(s => new SessionLineItemOptions
        {
            PriceData = new SessionLineItemPriceDataOptions
            {
                Currency = "bam",
                UnitAmount = (long)(s.CijenaPoKomadu * 100),
                ProductData = new SessionLineItemPriceDataProductDataOptions
                {
                    Name = $"{s.TipKarte.Dogadjaj.Naziv} - {s.TipKarte.Naziv}"
                }
            },
            Quantity = s.Kolicina
        }).ToList();

        if (narudzba.NaknadaZaUslugu > 0)
        {
            lineItems.Add(new SessionLineItemOptions
            {
                PriceData = new SessionLineItemPriceDataOptions
                {
                    Currency = "bam",
                    UnitAmount = (long)(narudzba.NaknadaZaUslugu * 100),
                    ProductData = new SessionLineItemPriceDataProductDataOptions { Name = "Naknada za uslugu" }
                },
                Quantity = 1
            });
        }

        var options = new SessionCreateOptions
        {
            PaymentMethodTypes = new List<string> { "card" },
            LineItems = lineItems,
            Mode = "payment",
            SuccessUrl = request.SuccessUrl ?? "https://example.com/success?session_id={CHECKOUT_SESSION_ID}",
            CancelUrl = request.CancelUrl ?? "https://example.com/cancel",
            ClientReferenceId = narudzba.Id.ToString(),
            Metadata = new Dictionary<string, string>
            {
                { "narudzba_id", narudzba.Id.ToString() },
                { "broj_narudzbe", narudzba.BrojNarudzbe }
            }
        };

        var service = new SessionService();
        var session = await service.CreateAsync(options);

        narudzba.StripeSessionId = session.Id;
        await _context.SaveChangesAsync();

        return new StripeCheckoutSessionDTO
        {
            SessionId = session.Id,
            Url = session.Url,
            NarudzbaId = narudzba.Id,
            BrojNarudzbe = narudzba.BrojNarudzbe
        };
    }

    public async Task<StripeSessionStatusDTO> GetSessionStatusAsync(string sessionId)
    {
        var service = new SessionService();
        var session = await service.GetAsync(sessionId);

        var narudzba = await _context.Narudzbe.FirstOrDefaultAsync(n => n.StripeSessionId == sessionId);

        return new StripeSessionStatusDTO
        {
            SessionId = session.Id,
            PaymentStatus = session.PaymentStatus,
            Status = session.Status,
            NarudzbaId = narudzba?.Id
        };
    }

    public async Task HandleWebhookAsync(string payload, string signature)
    {
        Event stripeEvent;
        try
        {
            stripeEvent = EventUtility.ConstructEvent(payload, signature, _webhookSecret);
        }
        catch (StripeException ex)
        {
            throw new UserException($"Neispravan Stripe webhook potpis: {ex.Message}");
        }

        if (stripeEvent.Type == "checkout.session.completed")
        {
            var session = stripeEvent.Data.Object as Session;
            if (session == null) return;

            if (!int.TryParse(session.ClientReferenceId, out var narudzbaId))
                return;

            await _narudzbeService.OznaciPlacenoAsync(narudzbaId, session.Id, session.PaymentIntentId);
        }
        else if (stripeEvent.Type == "charge.refunded")
        {
            var charge = stripeEvent.Data.Object as Charge;
            if (charge == null) return;

            var narudzba = await _context.Narudzbe
                .FirstOrDefaultAsync(n => n.StripePaymentIntentId == charge.PaymentIntentId);

            if (narudzba != null && narudzba.Status == "Paid")
                await _narudzbeService.RefundirajAsync(narudzba.Id);
        }
    }
}
