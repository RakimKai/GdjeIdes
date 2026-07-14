using System.IO;
using System.Security.Claims;
using GdjeIdes.Model.DTOs;
using GdjeIdes.Model.Exceptions;
using GdjeIdes.Model.Requests;
using GdjeIdes.Service.Interfaces;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace GdjeIdes.API.Controllers;

[ApiController]
[Route("api/[controller]")]
[Authorize]
public class StripeController : ControllerBase
{
    private readonly IStripeService _service;

    public StripeController(IStripeService service)
    {
        _service = service;
    }

    private int CurrentUserId()
    {
        var sub = User.FindFirst(ClaimTypes.NameIdentifier)?.Value ?? User.FindFirst("sub")?.Value;
        if (!int.TryParse(sub, out var id))
            throw new UserException("Nije moguće utvrditi korisnika iz tokena");
        return id;
    }

    [HttpPost("create-checkout-session")]
    public async Task<ActionResult<StripeCheckoutSessionDTO>> CreateCheckoutSession([FromBody] CheckoutSessionRequest request)
        => Ok(await _service.CreateCheckoutSessionAsync(CurrentUserId(), request));

    [HttpGet("session/{sessionId}")]
    public async Task<ActionResult<StripeSessionStatusDTO>> GetSession(string sessionId)
        => Ok(await _service.GetSessionStatusAsync(sessionId));

    [HttpPost("webhook")]
    [AllowAnonymous]
    public async Task<IActionResult> Webhook()
    {
        using var reader = new StreamReader(Request.Body);
        var payload = await reader.ReadToEndAsync();
        var signature = Request.Headers["Stripe-Signature"].ToString();
        await _service.HandleWebhookAsync(payload, signature);
        return Ok();
    }
}
