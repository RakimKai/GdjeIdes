using GdjeIdes.Model.DTOs;
using GdjeIdes.Service.Interfaces;
using Microsoft.AspNetCore.SignalR;

namespace GdjeIdes.API.Hubs;

public class NotificationPublisher : INotificationPublisher
{
    private readonly IHubContext<NotificationHub> _hub;

    public NotificationPublisher(IHubContext<NotificationHub> hub)
    {
        _hub = hub;
    }

    public async Task PushAsync(int primateljId, ObavijestDTO obavijest)
    {
        await _hub.Clients.Group($"user-{primateljId}").SendAsync("NovaObavijest", obavijest);
    }
}
