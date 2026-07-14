using EasyNetQ;
using GdjeIdes.Model.Messages;
using GdjeIdes.Service.Interfaces;
using Microsoft.Extensions.Configuration;
using Microsoft.Extensions.Logging;

namespace GdjeIdes.Service.Services;

public class EmailPublisher : IEmailPublisher, IDisposable
{
    private readonly IBus? _bus;
    private readonly ILogger<EmailPublisher> _logger;
    private readonly bool _enabled;

    public EmailPublisher(IConfiguration configuration, ILogger<EmailPublisher> logger)
    {
        _logger = logger;
        var host = configuration["RabbitMQ:Host"];
        var user = configuration["RabbitMQ:Username"];
        var pass = configuration["RabbitMQ:Password"];

        if (string.IsNullOrWhiteSpace(host))
        {
            _enabled = false;
            return;
        }

        try
        {
            var connStr = $"host={host};username={user};password={pass};timeout=10;publisherConfirms=true";
            _bus = RabbitHutch.CreateBus(connStr);
            _enabled = true;
        }
        catch (Exception ex)
        {
            _logger.LogWarning(ex, "RabbitMQ konekcija nije dostupna - emailovi se neće slati");
            _enabled = false;
        }
    }

    public async Task PublishAsync(EmailMessage message)
    {
        if (!_enabled || _bus == null)
        {
            _logger.LogInformation("Email queue onemogućen, preskačem: {Subject} -> {To}", message.Subject, message.To);
            return;
        }

        try
        {
            await _bus.PubSub.PublishAsync(message);
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Neuspješno slanje email poruke na RabbitMQ");
        }
    }

    public void Dispose() => _bus?.Dispose();
}
