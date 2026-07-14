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
[Route("api")]
[Authorize]
public class PratiteljiController : ControllerBase
{
    private readonly IPratiteljiService _service;

    public PratiteljiController(IPratiteljiService service)
    {
        _service = service;
    }

    private int CurrentUserId()
    {
        var sub = User.FindFirst(ClaimTypes.NameIdentifier)?.Value ?? User.FindFirst("sub")?.Value;
        if (!int.TryParse(sub, out var id))
            throw new UserException("Nije moguće utvrditi korisnika");
        return id;
    }

    // Korisnik prati korisnika
    [HttpPost("pratitelji/{korisnikId}")]
    public async Task<IActionResult> PratiKorisnika(int korisnikId)
    {
        await _service.PratiKorisnikaAsync(CurrentUserId(), korisnikId);
        return Ok();
    }

    [HttpDelete("pratitelji/{korisnikId}")]
    public async Task<IActionResult> OtpratiKorisnika(int korisnikId)
    {
        await _service.OtpratiKorisnikaAsync(CurrentUserId(), korisnikId);
        return Ok();
    }

    [HttpGet("pratitelji")]
    public async Task<ActionResult<PagedResult<PratiteljKorisnikDTO>>> MojiPratitelji([FromQuery] PratiteljiSearchObject search)
        => Ok(await _service.GetMojiPratiteljiAsync(CurrentUserId(), search));

    [HttpGet("pratim")]
    public async Task<ActionResult<PagedResult<PratiteljKorisnikDTO>>> KogaPratim([FromQuery] PratiteljiSearchObject search)
        => Ok(await _service.GetKogaPratimAsync(CurrentUserId(), search));

    // Izvodjac
    [HttpPost("izvodjaci/{izvodjacId}/prati")]
    public async Task<IActionResult> PratiIzvodjaca(int izvodjacId)
    {
        await _service.PratiIzvodjacaAsync(CurrentUserId(), izvodjacId);
        return Ok();
    }

    [HttpDelete("izvodjaci/{izvodjacId}/prati")]
    public async Task<IActionResult> OtpratiIzvodjaca(int izvodjacId)
    {
        await _service.OtpratiIzvodjacaAsync(CurrentUserId(), izvodjacId);
        return Ok();
    }

    [HttpGet("praceni-izvodjaci")]
    public async Task<ActionResult<IList<PratiteljIzvodjacaDTO>>> PraceniIzvodjaci()
        => Ok(await _service.GetPraceniIzvodjaciAsync(CurrentUserId()));

    // Organizator
    [HttpPost("organizatori/{organizatorId}/prati")]
    public async Task<IActionResult> PratiOrganizatora(int organizatorId)
    {
        await _service.PratiOrganizatoraAsync(CurrentUserId(), organizatorId);
        return Ok();
    }

    [HttpDelete("organizatori/{organizatorId}/prati")]
    public async Task<IActionResult> OtpratiOrganizatora(int organizatorId)
    {
        await _service.OtpratiOrganizatoraAsync(CurrentUserId(), organizatorId);
        return Ok();
    }

    [HttpGet("praceni-organizatori")]
    public async Task<ActionResult<IList<PratiteljOrganizatoraDTO>>> PraceniOrganizatori()
        => Ok(await _service.GetPraceniOrganizatoriAsync(CurrentUserId()));

    [HttpGet("pratitelji/izvodjac/{izvodjacId}/pratim")]
    public async Task<ActionResult<object>> PratimIzvodjaca(int izvodjacId)
        => Ok(new { pratim = await _service.PratimIzvodjacaAsync(CurrentUserId(), izvodjacId) });

    [HttpGet("pratitelji/organizator/{organizatorId}/pratim")]
    public async Task<ActionResult<object>> PratimOrganizatora(int organizatorId)
        => Ok(new { pratim = await _service.PratimOrganizatoraAsync(CurrentUserId(), organizatorId) });

    // Feed
    [HttpGet("praceni/feed")]
    public async Task<ActionResult<PagedResult<DogadjajDTO>>> Feed([FromQuery] int page = 1, [FromQuery] int pageSize = 20)
        => Ok(await _service.GetFeedAsync(CurrentUserId(), page, pageSize));
}
