using System.Security.Claims;
using GdjeIdes.Model.DTOs;
using GdjeIdes.Model.Exceptions;
using GdjeIdes.Model.Helpers;
using GdjeIdes.Model.Requests;
using GdjeIdes.Model.SearchObjects;
using GdjeIdes.Service.Interfaces;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace GdjeIdes.API.Controllers;

[ApiController]
[Route("api/[controller]")]
[Authorize]
public class NarudzbeController : ControllerBase
{
    private readonly INarudzbeService _service;

    public NarudzbeController(INarudzbeService service)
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

    [HttpGet]
    [Authorize(Roles = "Administrator")]
    public async Task<ActionResult<PagedResult<NarudzbaDTO>>> Get([FromQuery] NarudzbeSearchObject search)
        => Ok(await _service.GetAsync(search));

    [HttpGet("{id}")]
    public async Task<ActionResult<NarudzbaDTO>> GetById(int id)
        => Ok(await _service.GetByIdAsync(id));

    [HttpGet("moje")]
    public async Task<ActionResult<PagedResult<NarudzbaDTO>>> GetMoje([FromQuery] NarudzbeSearchObject search)
        => Ok(await _service.GetByKorisnikAsync(CurrentUserId(), search));

    [HttpPost]
    public async Task<ActionResult<NarudzbaDTO>> Kreiraj([FromBody] NarudzbaInsertRequest request)
        => Ok(await _service.KreirajAsync(CurrentUserId(), request));

    [HttpPost("{id}/oznaci-placeno")]
    [Authorize(Roles = "Administrator")]
    public async Task<ActionResult<NarudzbaDTO>> OznaciPlaceno(int id)
        => Ok(await _service.OznaciPlacenoAsync(id));

    // Demo fallback za mobile korisnika kad Stripe nije konfigurisan — vlasnik narudžbe smije potvrditi svoju.
    [HttpPost("{id}/simuliraj-placanje")]
    public async Task<ActionResult<NarudzbaDTO>> SimulirajPlacanje(int id)
    {
        var narudzba = await _service.GetByIdAsync(id);
        if (narudzba.KorisnikId != CurrentUserId())
            throw new UserException("Nije vaša narudžba");
        return Ok(await _service.OznaciPlacenoAsync(id));
    }

    [HttpGet("validiraj-promo")]
    [AllowAnonymous]
    public ActionResult<object> ValidirajPromo([FromQuery] string kod, [FromQuery] decimal iznos)
    {
        var normalized = kod?.Trim().ToUpperInvariant() ?? "";
        decimal postotak = normalized switch
        {
            "WELCOME10" => 0.10m,
            "STUDENT15" => 0.15m,
            "RS220" => 0.20m,
            _ => 0m
        };

        if (postotak == 0m)
        {
            return Ok(new
            {
                vazeci = false,
                popust = 0m,
                ukupno = iznos,
                poruka = string.IsNullOrWhiteSpace(kod) ? "Unesite promo kod." : $"Promo kod '{kod}' nije važeći."
            });
        }

        var popust = Math.Round(iznos * postotak, 2);
        var ukupno = iznos - popust;
        return Ok(new
        {
            vazeci = true,
            popust,
            ukupno,
            poruka = $"Promo kod primijenjen: -{(int)(postotak * 100)}%"
        });
    }

    [HttpPost("{id}/refundiraj")]
    [Authorize(Roles = "Administrator")]
    public async Task<ActionResult<NarudzbaDTO>> Refundiraj(int id)
        => Ok(await _service.RefundirajAsync(id));

    [HttpPost("{id}/otkazi")]
    public async Task<ActionResult<NarudzbaDTO>> Otkazi(int id)
        => Ok(await _service.OtkaziAsync(id));
}
