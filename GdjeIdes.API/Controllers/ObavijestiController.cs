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
public class ObavijestiController : ControllerBase
{
    private readonly IObavijestiService _service;

    public ObavijestiController(IObavijestiService service)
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

    [HttpGet]
    public async Task<ActionResult<PagedResult<ObavijestDTO>>> Get([FromQuery] ObavijestiSearchObject search)
        => Ok(await _service.GetForKorisnikAsync(CurrentUserId(), search));

    [HttpGet("broj-neprocitanih")]
    public async Task<ActionResult<int>> BrojNeprocitanih()
        => Ok(await _service.BrojNeprocitanihAsync(CurrentUserId()));

    [HttpPut("{id}/procitano")]
    public async Task<ActionResult<ObavijestDTO>> Procitano(int id)
        => Ok(await _service.OznaciProcitanoAsync(id));

    [HttpPut("sve-procitano")]
    public async Task<IActionResult> SveProcitano()
    {
        await _service.OznaciSveProcitanoAsync(CurrentUserId());
        return Ok();
    }
}
