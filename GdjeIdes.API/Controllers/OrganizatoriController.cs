using GdjeIdes.Model.DTOs;
using GdjeIdes.Model.Requests;
using GdjeIdes.Model.SearchObjects;
using GdjeIdes.Service.Interfaces;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace GdjeIdes.API.Controllers;

public class OrganizatoriController : BaseCRUDController<OrganizatorDTO, OrganizatoriSearchObject, OrganizatoriUpsertRequest, OrganizatoriUpsertRequest>
{
    public OrganizatoriController(IOrganizatoriService service) : base(service)
    {
    }

    [HttpGet]
    [AllowAnonymous]
    public override async Task<ActionResult<Model.Helpers.PagedResult<OrganizatorDTO>>> Get([FromQuery] OrganizatoriSearchObject search)
    {
        return await base.Get(search);
    }

    [HttpGet("{id}")]
    [AllowAnonymous]
    public override async Task<ActionResult<OrganizatorDTO>> GetById(int id)
    {
        return await base.GetById(id);
    }

    [HttpPost]
    [Authorize(Roles = "Administrator")]
    public override async Task<ActionResult<OrganizatorDTO>> Insert([FromBody] OrganizatoriUpsertRequest request)
    {
        return await base.Insert(request);
    }

    [HttpPut("{id}")]
    [Authorize(Roles = "Administrator")]
    public override async Task<ActionResult<OrganizatorDTO>> Update(int id, [FromBody] OrganizatoriUpsertRequest request)
    {
        return await base.Update(id, request);
    }

    [HttpDelete("{id}")]
    [Authorize(Roles = "Administrator")]
    public override async Task<ActionResult<OrganizatorDTO>> Delete(int id)
    {
        return await base.Delete(id);
    }
}
