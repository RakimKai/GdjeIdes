using System.Net.Http.Headers;
using System.Net.Http.Json;
using System.Text.Json;
using GdjeIdes.Model.DTOs;
using GdjeIdes.Model.Requests;

namespace GdjeIdes.Tests;

internal static class Helpers
{
    public static readonly JsonSerializerOptions Json = new(JsonSerializerDefaults.Web);

    public static async Task<LoginResponseDTO> LoginAsync(HttpClient client, string username, string password)
    {
        var resp = await client.PostAsJsonAsync("/api/auth/login",
            new LoginRequest { KorisnickoIme = username, Lozinka = password });
        resp.EnsureSuccessStatusCode();
        return (await resp.Content.ReadFromJsonAsync<LoginResponseDTO>(Json))!;
    }

    public static void Authorize(HttpClient client, string token)
    {
        client.DefaultRequestHeaders.Authorization = new AuthenticationHeaderValue("Bearer", token);
    }

    public static async Task<HttpClient> AsAdminAsync(GdjeIdesWebFactory factory)
    {
        var client = factory.CreateClient();
        var lr = await LoginAsync(client, "admintest", "admin123");
        Authorize(client, lr.Token);
        return client;
    }

    public static async Task<HttpClient> AsUserAsync(GdjeIdesWebFactory factory)
    {
        var client = factory.CreateClient();
        var lr = await LoginAsync(client, "mobiletest", "user123");
        Authorize(client, lr.Token);
        return client;
    }
}
