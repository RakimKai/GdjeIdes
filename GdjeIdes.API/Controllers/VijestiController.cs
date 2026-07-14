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

public class VijestiController : BaseCRUDController<VijestDTO, VijestiSearchObject, VijestiUpsertRequest, VijestiUpsertRequest>
{
    private readonly IVijestiService _service;

    public VijestiController(IVijestiService service) : base(service)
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
    public override Task<ActionResult<PagedResult<VijestDTO>>> Get([FromQuery] VijestiSearchObject search) => base.Get(search);

    [HttpGet("{id}")]
    [AllowAnonymous]
    public override Task<ActionResult<VijestDTO>> GetById(int id) => base.GetById(id);

    [HttpPost]
    [Authorize(Roles = "Administrator")]
    public override async Task<ActionResult<VijestDTO>> Insert([FromBody] VijestiUpsertRequest request)
        => Ok(await _service.KreirajZaAutoraAsync(CurrentUserId(), request));

    [HttpPut("{id}")]
    [Authorize(Roles = "Administrator")]
    public override Task<ActionResult<VijestDTO>> Update(int id, [FromBody] VijestiUpsertRequest request) => base.Update(id, request);

    [HttpDelete("{id}")]
    [Authorize(Roles = "Administrator")]
    public override Task<ActionResult<VijestDTO>> Delete(int id) => base.Delete(id);
}
