using GdjeIdes.Model.DTOs;
using GdjeIdes.Model.Requests;
using GdjeIdes.Model.SearchObjects;
using GdjeIdes.Service.Interfaces;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace GdjeIdes.API.Controllers;

public class MjestaController : BaseCRUDController<MjestoDTO, MjestaSearchObject, MjestaUpsertRequest, MjestaUpsertRequest>
{
    public MjestaController(IMjestaService service) : base(service)
    {
    }

    [HttpGet]
    [AllowAnonymous]
    public override async Task<ActionResult<Model.Helpers.PagedResult<MjestoDTO>>> Get([FromQuery] MjestaSearchObject search)
    {
        return await base.Get(search);
    }

    [HttpGet("{id}")]
    [AllowAnonymous]
    public override async Task<ActionResult<MjestoDTO>> GetById(int id)
    {
        return await base.GetById(id);
    }

    [HttpPost]
    [Authorize(Roles = "Administrator")]
    public override async Task<ActionResult<MjestoDTO>> Insert([FromBody] MjestaUpsertRequest request)
    {
        return await base.Insert(request);
    }

    [HttpPut("{id}")]
    [Authorize(Roles = "Administrator")]
    public override async Task<ActionResult<MjestoDTO>> Update(int id, [FromBody] MjestaUpsertRequest request)
    {
        return await base.Update(id, request);
    }

    [HttpDelete("{id}")]
    [Authorize(Roles = "Administrator")]
    public override async Task<ActionResult<MjestoDTO>> Delete(int id)
    {
        return await base.Delete(id);
    }
}
