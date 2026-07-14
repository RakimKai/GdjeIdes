using GdjeIdes.Model.DTOs;

namespace GdjeIdes.Service.Interfaces;

public interface INotificationPublisher
{
    Task PushAsync(int primateljId, ObavijestDTO obavijest);
}
