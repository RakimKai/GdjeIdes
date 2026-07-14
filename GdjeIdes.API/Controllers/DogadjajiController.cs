using System.Security.Claims;
using GdjeIdes.Model.DTOs;
using GdjeIdes.Model.Exceptions;
using GdjeIdes.Model.Requests;
using GdjeIdes.Model.SearchObjects;
using GdjeIdes.Service.Interfaces;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace GdjeIdes.API.Controllers;

public class DogadjajiController : BaseCRUDController<DogadjajDTO, DogadjajiSearchObject, DogadjajiInsertRequest, DogadjajiUpdateRequest>
{
    private readonly IDogadjajiService _dogadjajiService;

    public DogadjajiController(IDogadjajiService service) : base(service)
    {
        _dogadjajiService = service;
    }

    [HttpGet]
    [AllowAnonymous]
    public override async Task<ActionResult<Model.Helpers.PagedResult<DogadjajDTO>>> Get([FromQuery] DogadjajiSearchObject search)
    {
        return await base.Get(search);
    }

    [HttpGet("{id}")]
    [AllowAnonymous]
    public override async Task<ActionResult<DogadjajDTO>> GetById(int id)
    {
        await _dogadjajiService.IncrementPregledaAsync(id);
        return await base.GetById(id);
    }

    [HttpGet("trending")]
    [AllowAnonymous]
    public async Task<ActionResult<IList<DogadjajDTO>>> GetTrending([FromQuery] int count = 10)
    {
        var result = await _dogadjajiService.GetTrendingAsync(count);
        return Ok(result);
    }

    [HttpGet("featured")]
    [AllowAnonymous]
    public async Task<ActionResult<IList<DogadjajDTO>>> GetFeatured([FromQuery] int count = 5)
    {
        var result = await _dogadjajiService.GetFeaturedAsync(count);
        return Ok(result);
    }

    [HttpGet("moji-posjeceni")]
    [Authorize]
    public async Task<ActionResult<Model.Helpers.PagedResult<DogadjajDTO>>> GetMojiPosjeceni([FromQuery] DogadjajiSearchObject search)
    {
        var sub = User.FindFirst(ClaimTypes.NameIdentifier)?.Value ?? User.FindFirst("sub")?.Value;
        if (!int.TryParse(sub, out var uid))
            throw new UserException("Nije moguće utvrditi korisnika");
        return Ok(await _dogadjajiService.GetMojiPosjeceniAsync(uid, search));
    }

    [HttpPost]
    [Authorize(Roles = "Administrator,Organizator")]
    public override async Task<ActionResult<DogadjajDTO>> Insert([FromBody] DogadjajiInsertRequest request)
    {
        return await base.Insert(request);
    }

    [HttpPut("{id}")]
    [Authorize(Roles = "Administrator,Organizator")]
    public override async Task<ActionResult<DogadjajDTO>> Update(int id, [FromBody] DogadjajiUpdateRequest request)
    {
        return await base.Update(id, request);
    }

    [HttpDelete("{id}")]
    [Authorize(Roles = "Administrator")]
    public override async Task<ActionResult<DogadjajDTO>> Delete(int id)
    {
        return await base.Delete(id);
    }
}
