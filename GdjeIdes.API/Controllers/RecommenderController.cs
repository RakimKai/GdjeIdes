using GdjeIdes.Model.DTOs;
using GdjeIdes.Service.Interfaces;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace GdjeIdes.API.Controllers;

[ApiController]
[Route("api/[controller]")]
public class RecommenderController : ControllerBase
{
    private readonly IRecommenderService _service;

    public RecommenderController(IRecommenderService service)
    {
        _service = service;
    }

    [HttpGet("za-vas/{korisnikId}")]
    [Authorize]
    public async Task<ActionResult<IList<DogadjajDTO>>> ZaVas(int korisnikId, [FromQuery] int count = 10)
        => Ok(await _service.GetZaVasAsync(korisnikId, count));

    [HttpGet("slicni/{dogadjajId}")]
    [AllowAnonymous]
    public async Task<ActionResult<IList<DogadjajDTO>>> Slicni(int dogadjajId, [FromQuery] int count = 10)
        => Ok(await _service.GetSlicneAsync(dogadjajId, count));

    [HttpGet("trending")]
    [AllowAnonymous]
    public async Task<ActionResult<IList<DogadjajDTO>>> Trending([FromQuery] int count = 10)
        => Ok(await _service.GetTrendingAsync(count));

    [HttpGet("nearby")]
    [AllowAnonymous]
    public async Task<ActionResult<IList<DogadjajDTO>>> Nearby(
        [FromQuery] double latitude,
        [FromQuery] double longitude,
        [FromQuery] double radiusKm = 50,
        [FromQuery] int count = 20)
        => Ok(await _service.GetNearbyAsync(latitude, longitude, radiusKm, count));

    [HttpPost("train")]
    [Authorize(Roles = "Administrator")]
    public async Task<ActionResult<string>> Train()
        => Ok(await _service.TrainAsync());
}
