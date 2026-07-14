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
public class PrijaveController : ControllerBase
{
    private readonly IPrijaveService _service;

    public PrijaveController(IPrijaveService service)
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
    [Authorize(Roles = "Administrator")]
    public async Task<ActionResult<PagedResult<PrijavaDTO>>> Get([FromQuery] PrijaveSearchObject search)
        => Ok(await _service.GetAsync(search));

    [HttpGet("{id}")]
    [Authorize(Roles = "Administrator")]
    public async Task<ActionResult<PrijavaDTO>> GetById(int id)
        => Ok(await _service.GetByIdAsync(id));

    [HttpPost]
    public async Task<ActionResult<PrijavaDTO>> Kreiraj([FromBody] PrijavaInsertRequest request)
        => Ok(await _service.KreirajAsync(CurrentUserId(), request));

    [HttpPut("{id}/odobri")]
    [Authorize(Roles = "Administrator")]
    public async Task<ActionResult<PrijavaDTO>> Odobri(int id)
        => Ok(await _service.OdobriAsync(id, CurrentUserId()));

    [HttpPut("{id}/odbij")]
    [Authorize(Roles = "Administrator")]
    public async Task<ActionResult<PrijavaDTO>> Odbij(int id)
        => Ok(await _service.OdbijAsync(id, CurrentUserId()));
}
