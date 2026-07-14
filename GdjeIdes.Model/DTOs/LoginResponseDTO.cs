namespace GdjeIdes.Model.DTOs;

public class LoginResponseDTO
{
    public string Token { get; set; } = null!;
    public DateTime ExpiresAt { get; set; }
    public KorisnikDTO User { get; set; } = null!;
}
