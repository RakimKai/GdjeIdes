using GdjeIdes.Model.DTOs;
using GdjeIdes.Model.Requests;
using GdjeIdes.Model.SearchObjects;
using GdjeIdes.Service.Interfaces;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace GdjeIdes.API.Controllers;

public class KorisniciController : BaseCRUDController<KorisnikDTO, KorisniciSearchObject, KorisniciInsertRequest, KorisniciUpdateRequest>
{
    private readonly IKorisniciService _korisniciService;

    public KorisniciController(IKorisniciService service) : base(service)
    {
        _korisniciService = service;
    }

    [HttpPost("login")]
    [AllowAnonymous]
    public async Task<ActionResult<KorisnikDTO>> Login([FromBody] LoginRequest request)
    {
        var result = await _korisniciService.LoginAsync(request);
        return Ok(result);
    }

    [HttpPost("register")]
    [AllowAnonymous]
    public async Task<ActionResult<KorisnikDTO>> Register([FromBody] KorisniciInsertRequest request)
    {
        var result = await _korisniciService.RegisterAsync(request);
        return Ok(result);
    }

    [HttpGet("{id}/profil")]
    public async Task<ActionResult<KorisnikDTO>> GetProfil(int id)
    {
        var result = await _korisniciService.GetProfilAsync(id);
        return Ok(result);
    }

    [HttpPost("{id}/promijeni-lozinku")]
    public async Task<ActionResult<KorisnikDTO>> PromijeniLozinku(int id, [FromBody] PromjenaLozinkeRequest request)
    {
        var result = await _korisniciService.PromijeniLozinkuAsync(id, request);
        return Ok(result);
    }

    [HttpPost("{id}/aktiviraj")]
    [Authorize(Roles = "Administrator")]
    public async Task<ActionResult<KorisnikDTO>> Aktiviraj(int id)
    {
        var result = await _korisniciService.AktivirajAsync(id);
        return Ok(result);
    }
}
