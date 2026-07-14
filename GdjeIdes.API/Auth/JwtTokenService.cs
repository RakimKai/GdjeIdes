using System.IdentityModel.Tokens.Jwt;
using System.Security.Claims;
using System.Text;
using GdjeIdes.Model.DTOs;
using Microsoft.IdentityModel.Tokens;

namespace GdjeIdes.API.Auth;

public interface IJwtTokenService
{
    string GenerateToken(KorisnikDTO korisnik);
    DateTime GetExpirationTime();
}

public class JwtTokenService : IJwtTokenService
{
    private readonly IConfiguration _configuration;

    public JwtTokenService(IConfiguration configuration)
    {
        _configuration = configuration;
    }

    public string GenerateToken(KorisnikDTO korisnik)
    {
        var key = _configuration["Jwt:Key"] ?? throw new InvalidOperationException("JWT Key not configured");
        var issuer = _configuration["Jwt:Issuer"] ?? "GdjeIdes.API";
        var audience = _configuration["Jwt:Audience"] ?? "GdjeIdes.Clients";
        var expirationMinutes = int.Parse(_configuration["Jwt:ExpirationMinutes"] ?? "60");

        var securityKey = new SymmetricSecurityKey(Encoding.UTF8.GetBytes(key));
        var credentials = new SigningCredentials(securityKey, SecurityAlgorithms.HmacSha256);

        var claims = new List<Claim>
        {
            new Claim(JwtRegisteredClaimNames.Sub, korisnik.Id.ToString()),
            new Claim(JwtRegisteredClaimNames.Email, korisnik.Email ?? ""),
            new Claim(JwtRegisteredClaimNames.Name, $"{korisnik.Ime} {korisnik.Prezime}"),
            new Claim(ClaimTypes.NameIdentifier, korisnik.Id.ToString()),
            new Claim(ClaimTypes.Name, korisnik.KorisnickoIme ?? ""),
            new Claim(JwtRegisteredClaimNames.Jti, Guid.NewGuid().ToString())
        };

        foreach (var uloga in korisnik.Uloge ?? new List<string>())
        {
            claims.Add(new Claim(ClaimTypes.Role, uloga));
        }

        var token = new JwtSecurityToken(
            issuer: issuer,
            audience: audience,
            claims: claims,
            expires: GetExpirationTime(),
            signingCredentials: credentials
        );

        return new JwtSecurityTokenHandler().WriteToken(token);
    }

    public DateTime GetExpirationTime()
    {
        var expirationMinutes = int.Parse(_configuration["Jwt:ExpirationMinutes"] ?? "60");
        return DateTime.UtcNow.AddMinutes(expirationMinutes);
    }
}
