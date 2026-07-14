using GdjeIdes.Model.Helpers;
using GdjeIdes.Service.Interfaces;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace GdjeIdes.API.Controllers;

[ApiController]
[Route("api/[controller]")]
[Authorize]
public abstract class BaseController<TModel, TSearch> : ControllerBase
    where TModel : class
    where TSearch : class
{
    protected readonly IService<TModel, TSearch> Service;

    protected BaseController(IService<TModel, TSearch> service)
    {
        Service = service;
    }

    [HttpGet]
    public virtual async Task<ActionResult<PagedResult<TModel>>> Get([FromQuery] TSearch search)
    {
        var result = await Service.GetAsync(search);
        return Ok(result);
    }

    [HttpGet("{id}")]
    public virtual async Task<ActionResult<TModel>> GetById(int id)
    {
        var result = await Service.GetByIdAsync(id);
        return Ok(result);
    }
}
