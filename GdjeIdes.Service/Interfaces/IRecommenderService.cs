using GdjeIdes.Model.DTOs;

namespace GdjeIdes.Service.Interfaces;

public interface IRecommenderService
{
    Task<IList<DogadjajDTO>> GetZaVasAsync(int korisnikId, int count = 10);
    Task<IList<DogadjajDTO>> GetSlicneAsync(int dogadjajId, int count = 10);
    Task<IList<DogadjajDTO>> GetTrendingAsync(int count = 10);
    Task<IList<DogadjajDTO>> GetNearbyAsync(double latitude, double longitude, double radiusKm = 50, int count = 20);
    Task<string> TrainAsync();
}
