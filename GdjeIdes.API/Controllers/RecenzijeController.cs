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

public class RecenzijeController : BaseCRUDController<RecenzijaDTO, RecenzijeSearchObject, RecenzijeInsertRequest, RecenzijeUpdateRequest>
{
    private readonly IRecenzijeService _service;

    public RecenzijeController(IRecenzijeService service) : base(service)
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
    [AllowAnonymous]
    public override Task<ActionResult<PagedResult<RecenzijaDTO>>> Get([FromQuery] RecenzijeSearchObject search)
        => base.Get(search);

    [HttpGet("{id}")]
    [AllowAnonymous]
    public override Task<ActionResult<RecenzijaDTO>> GetById(int id) => base.GetById(id);

    [HttpGet("trending")]
    [AllowAnonymous]
    public async Task<ActionResult<PagedResult<RecenzijaDTO>>> Trending([FromQuery] RecenzijeSearchObject search)
        => Ok(await _service.GetTrendingAsync(search));

    [HttpGet("praceni")]
    public async Task<ActionResult<PagedResult<RecenzijaDTO>>> Praceni([FromQuery] RecenzijeSearchObject search)
        => Ok(await _service.GetOdPracenihAsync(CurrentUserId(), search));

    [HttpGet("za-vas")]
    public async Task<ActionResult<PagedResult<RecenzijaDTO>>> ZaVas([FromQuery] RecenzijeSearchObject search)
        => Ok(await _service.GetZaVasAsync(CurrentUserId(), search));

    [HttpPost]
    public override async Task<ActionResult<RecenzijaDTO>> Insert([FromBody] RecenzijeInsertRequest request)
        => Ok(await _service.KreirajZaKorisnikaAsync(CurrentUserId(), request));

    [HttpPut("{id}")]
    public override Task<ActionResult<RecenzijaDTO>> Update(int id, [FromBody] RecenzijeUpdateRequest request)
        => base.Update(id, request);

    [HttpDelete("{id}")]
    public override Task<ActionResult<RecenzijaDTO>> Delete(int id) => base.Delete(id);

    [HttpPost("{id}/lajk")]
    public async Task<ActionResult<RecenzijaDTO>> Lajk(int id)
        => Ok(await _service.LajkajAsync(id, CurrentUserId()));

    [HttpPost("{id}/lajkaj")]
    [Authorize]
    public async Task<ActionResult<object>> Lajkaj(int id)
    {
        var (jeLajkovana, brojLajkova) = await _service.ToggleLajkAsync(id, CurrentUserId());
        return Ok(new { jeLajkovana, brojLajkova });
    }

    [HttpGet("{id}/komentari")]
    [AllowAnonymous]
    public async Task<ActionResult<List<RecenzijaKomentarDTO>>> GetKomentari(int id)
        => Ok(await _service.GetKomentariAsync(id));

    public class DodajKomentarRequest
    {
        public string Tekst { get; set; } = string.Empty;
    }

    [HttpPost("{id}/komentari")]
    [Authorize]
    public async Task<ActionResult<RecenzijaKomentarDTO>> DodajKomentar(int id, [FromBody] DodajKomentarRequest request)
        => Ok(await _service.DodajKomentarAsync(id, CurrentUserId(), request?.Tekst ?? string.Empty));

    [HttpDelete("komentari/{komentarId}")]
    [Authorize]
    public async Task<IActionResult> ObrisiKomentar(int komentarId)
    {
        await _service.ObrisiKomentarAsync(komentarId, CurrentUserId());
        return NoContent();
    }
}
