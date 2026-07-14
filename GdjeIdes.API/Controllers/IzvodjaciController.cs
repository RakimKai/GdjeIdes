using GdjeIdes.Model.DTOs;
using GdjeIdes.Model.Requests;
using GdjeIdes.Model.SearchObjects;
using GdjeIdes.Service.Interfaces;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace GdjeIdes.API.Controllers;

public class IzvodjaciController : BaseCRUDController<IzvodjacDTO, IzvodjaciSearchObject, IzvodjaciUpsertRequest, IzvodjaciUpsertRequest>
{
    private readonly IIzvodjaciService _izvodjaciService;

    public IzvodjaciController(IIzvodjaciService service) : base(service)
    {
        _izvodjaciService = service;
    }

    [HttpGet]
    [AllowAnonymous]
    public override async Task<ActionResult<Model.Helpers.PagedResult<IzvodjacDTO>>> Get([FromQuery] IzvodjaciSearchObject search)
    {
        return await base.Get(search);
    }

    [HttpGet("{id}")]
    [AllowAnonymous]
    public override async Task<ActionResult<IzvodjacDTO>> GetById(int id)
    {
        return await base.GetById(id);
    }

    [HttpGet("trending")]
    [AllowAnonymous]
    public async Task<ActionResult<IList<IzvodjacDTO>>> GetTrending([FromQuery] int count = 10)
    {
        var result = await _izvodjaciService.GetTrendingAsync(count);
        return Ok(result);
    }

    [HttpPost]
    [Authorize(Roles = "Administrator")]
    public override async Task<ActionResult<IzvodjacDTO>> Insert([FromBody] IzvodjaciUpsertRequest request)
    {
        return await base.Insert(request);
    }

    [HttpPut("{id}")]
    [Authorize(Roles = "Administrator")]
    public override async Task<ActionResult<IzvodjacDTO>> Update(int id, [FromBody] IzvodjaciUpsertRequest request)
    {
        return await base.Update(id, request);
    }

    [HttpDelete("{id}")]
    [Authorize(Roles = "Administrator")]
    public override async Task<ActionResult<IzvodjacDTO>> Delete(int id)
    {
        return await base.Delete(id);
    }
}
