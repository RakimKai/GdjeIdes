using GdjeIdes.Service.Interfaces;
using Microsoft.AspNetCore.Mvc;

namespace GdjeIdes.API.Controllers;

public abstract class BaseCRUDController<TModel, TSearch, TInsert, TUpdate> : BaseController<TModel, TSearch>
    where TModel : class
    where TSearch : class
    where TInsert : class
    where TUpdate : class
{
    protected new readonly ICRUDService<TModel, TSearch, TInsert, TUpdate> Service;

    protected BaseCRUDController(ICRUDService<TModel, TSearch, TInsert, TUpdate> service) : base(service)
    {
        Service = service;
    }

    [HttpPost]
    public virtual async Task<ActionResult<TModel>> Insert([FromBody] TInsert request)
    {
        var result = await Service.InsertAsync(request);
        return Ok(result);
    }

    [HttpPut("{id}")]
    public virtual async Task<ActionResult<TModel>> Update(int id, [FromBody] TUpdate request)
    {
        var result = await Service.UpdateAsync(id, request);
        return Ok(result);
    }

    [HttpDelete("{id}")]
    public virtual async Task<ActionResult<TModel>> Delete(int id)
    {
        var result = await Service.DeleteAsync(id);
        return Ok(result);
    }
}
