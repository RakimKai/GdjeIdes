using GdjeIdes.Model.DTOs;
using GdjeIdes.Model.Requests;
using GdjeIdes.Model.SearchObjects;
using GdjeIdes.Service.Interfaces;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace GdjeIdes.API.Controllers;

public class KategorijeController : BaseCRUDController<KategorijaDTO, KategorijeSearchObject, KategorijeUpsertRequest, KategorijeUpsertRequest>
{
    public KategorijeController(IKategorijeService service) : base(service)
    {
    }

    [HttpGet]
    [AllowAnonymous]
    public override async Task<ActionResult<Model.Helpers.PagedResult<KategorijaDTO>>> Get([FromQuery] KategorijeSearchObject search)
    {
        return await base.Get(search);
    }

    [HttpGet("{id}")]
    [AllowAnonymous]
    public override async Task<ActionResult<KategorijaDTO>> GetById(int id)
    {
        return await base.GetById(id);
    }

    [HttpPost]
    [Authorize(Roles = "Administrator")]
    public override async Task<ActionResult<KategorijaDTO>> Insert([FromBody] KategorijeUpsertRequest request)
    {
        return await base.Insert(request);
    }

    [HttpPut("{id}")]
    [Authorize(Roles = "Administrator")]
    public override async Task<ActionResult<KategorijaDTO>> Update(int id, [FromBody] KategorijeUpsertRequest request)
    {
        return await base.Update(id, request);
    }

    [HttpDelete("{id}")]
    [Authorize(Roles = "Administrator")]
    public override async Task<ActionResult<KategorijaDTO>> Delete(int id)
    {
        return await base.Delete(id);
    }
}
