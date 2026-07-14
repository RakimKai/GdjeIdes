using System.Security.Claims;
using GdjeIdes.Model.DTOs;
using GdjeIdes.Model.Exceptions;
using GdjeIdes.Service.Interfaces;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace GdjeIdes.API.Controllers;

[ApiController]
[Route("api/favoriti")]
[Authorize]
public class FavoritiController : ControllerBase
{
    private readonly IFavoritiService _service;

    public FavoritiController(IFavoritiService service)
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

    [HttpPost("toggle/{dogadjajId}")]
    public async Task<IActionResult> Toggle(int dogadjajId)
    {
        var isFavorit = await _service.ToggleAsync(CurrentUserId(), dogadjajId);
        return Ok(new { isFavorit });
    }

    [HttpGet("moje")]
    public async Task<ActionResult<IList<DogadjajDTO>>> Moje()
        => Ok(await _service.GetMojeAsync(CurrentUserId()));
}
