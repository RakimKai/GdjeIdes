using System.Security.Claims;
using GdjeIdes.Model.DTOs;
using GdjeIdes.Model.Exceptions;
using GdjeIdes.Model.Helpers;
using GdjeIdes.Model.SearchObjects;
using GdjeIdes.Service.Interfaces;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace GdjeIdes.API.Controllers;

[ApiController]
[Route("api/[controller]")]
[Authorize]
public class KarteController : ControllerBase
{
    private readonly IKarteService _service;
    private readonly IQRCodeService _qrService;

    public KarteController(IKarteService service, IQRCodeService qrService)
    {
        _service = service;
        _qrService = qrService;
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
    public async Task<ActionResult<PagedResult<KartaDTO>>> Get([FromQuery] KarteSearchObject search)
        => Ok(await _service.GetAsync(search));

    [HttpGet("moje")]
    public async Task<ActionResult<PagedResult<KartaDTO>>> GetMoje([FromQuery] KarteSearchObject search)
        => Ok(await _service.GetByKorisnikAsync(CurrentUserId(), search));

    [HttpGet("{qrKod}/validacija")]
    [Authorize(Roles = "Administrator,Organizator")]
    public async Task<ActionResult<KartaValidationDTO>> Validacija(string qrKod)
        => Ok(await _service.ValidirajAsync(qrKod));

    [HttpPost("{qrKod}/koristi")]
    [Authorize(Roles = "Administrator,Organizator")]
    public async Task<ActionResult<KartaValidationDTO>> Koristi(string qrKod)
        => Ok(await _service.OznaciKoristenuAsync(qrKod));

    [HttpGet("{qrKod}/qr-slika")]
    public ActionResult QrSlika(string qrKod)
    {
        var bytes = _qrService.GenerirajSliku(qrKod);
        return File(bytes, "image/png");
    }
}
