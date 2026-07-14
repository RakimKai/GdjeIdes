using GdjeIdes.Model.DTOs;
using GdjeIdes.Model.Requests;
using GdjeIdes.Service.Interfaces;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace GdjeIdes.API.Auth;

[ApiController]
[Route("api/[controller]")]
public class AuthController : ControllerBase
{
    private readonly IKorisniciService _korisniciService;
    private readonly IJwtTokenService _jwtTokenService;

    public AuthController(IKorisniciService korisniciService, IJwtTokenService jwtTokenService)
    {
        _korisniciService = korisniciService;
        _jwtTokenService = jwtTokenService;
    }

    [HttpPost("login")]
    [AllowAnonymous]
    public async Task<ActionResult<LoginResponseDTO>> Login([FromBody] LoginRequest request)
    {
        var korisnik = await _korisniciService.LoginAsync(request);

        var token = _jwtTokenService.GenerateToken(korisnik);
        var expiresAt = _jwtTokenService.GetExpirationTime();

        return Ok(new LoginResponseDTO
        {
            Token = token,
            ExpiresAt = expiresAt,
            User = korisnik
        });
    }

    [HttpPost("register")]
    [AllowAnonymous]
    public async Task<ActionResult<LoginResponseDTO>> Register([FromBody] KorisniciInsertRequest request)
    {
        var korisnik = await _korisniciService.RegisterAsync(request);

        var token = _jwtTokenService.GenerateToken(korisnik);
        var expiresAt = _jwtTokenService.GetExpirationTime();

        return Ok(new LoginResponseDTO
        {
            Token = token,
            ExpiresAt = expiresAt,
            User = korisnik
        });
    }
}
