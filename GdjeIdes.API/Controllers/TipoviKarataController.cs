using GdjeIdes.Model.DTOs;
using GdjeIdes.Model.Requests;
using GdjeIdes.Model.SearchObjects;
using GdjeIdes.Service.Interfaces;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace GdjeIdes.API.Controllers;

public class TipoviKarataController : BaseCRUDController<TipKarteDTO, TipoviKarataSearchObject, TipoviKarataUpsertRequest, TipoviKarataUpsertRequest>
{
    private readonly ITipoviKarataService _service;

    public TipoviKarataController(ITipoviKarataService service) : base(service)
    {
        _service = service;
    }

    [HttpGet]
    [AllowAnonymous]
    public override async Task<ActionResult<Model.Helpers.PagedResult<TipKarteDTO>>> Get([FromQuery] TipoviKarataSearchObject search)
        => await base.Get(search);

    [HttpGet("{id}")]
    [AllowAnonymous]
    public override async Task<ActionResult<TipKarteDTO>> GetById(int id) => await base.GetById(id);

    [HttpGet("po-dogadjaju/{dogadjajId}")]
    [AllowAnonymous]
    public async Task<ActionResult<IList<TipKarteDTO>>> GetByDogadjaj(int dogadjajId)
        => Ok(await _service.GetByDogadjajAsync(dogadjajId));

    [HttpPost]
    [Authorize(Roles = "Administrator,Organizator")]
    public override Task<ActionResult<TipKarteDTO>> Insert([FromBody] TipoviKarataUpsertRequest request) => base.Insert(request);

    [HttpPut("{id}")]
    [Authorize(Roles = "Administrator,Organizator")]
    public override Task<ActionResult<TipKarteDTO>> Update(int id, [FromBody] TipoviKarataUpsertRequest request) => base.Update(id, request);

    [HttpDelete("{id}")]
    [Authorize(Roles = "Administrator,Organizator")]
    public override Task<ActionResult<TipKarteDTO>> Delete(int id) => base.Delete(id);
}
