using EasyNetQ;
using GdjeIdes.Model.Messages;

namespace GdjeIdes.RabbitMQ;

public class Worker : BackgroundService
{
    private readonly ILogger<Worker> _logger;
    private readonly IEmailSender _emailSender;
    private readonly RabbitOptions _rabbit;
    private IBus? _bus;

    public Worker(ILogger<Worker> logger, IEmailSender emailSender, RabbitOptions rabbit)
    {
        _logger = logger;
        _emailSender = emailSender;
        _rabbit = rabbit;
    }

    protected override async Task ExecuteAsync(CancellationToken stoppingToken)
    {
        while (!stoppingToken.IsCancellationRequested && _bus == null)
        {
            try
            {
                var connStr = $"host={_rabbit.Host};username={_rabbit.Username};password={_rabbit.Password};timeout=10";
                _bus = RabbitHutch.CreateBus(connStr);
                _logger.LogInformation("Povezan na RabbitMQ {Host}", _rabbit.Host);
            }
            catch (Exception ex)
            {
                _logger.LogWarning(ex, "RabbitMQ nedostupan, pokušavam ponovo za 5s");
                await Task.Delay(TimeSpan.FromSeconds(5), stoppingToken);
            }
        }

        if (_bus == null) return;

        await _bus.PubSub.SubscribeAsync<EmailMessage>("gdjeides-mailer", async msg =>
        {
            try
            {
                _logger.LogInformation("Obrada emaila: {Subject} -> {To}", msg.Subject, msg.To);
                await _emailSender.SendAsync(msg, stoppingToken);
            }
            catch (Exception ex)
            {
                _logger.LogError(ex, "Greška pri slanju emaila za {To}", msg.To);
            }
        }, cancellationToken: stoppingToken);

        await Task.Delay(Timeout.Infinite, stoppingToken);
    }

    public override void Dispose()
    {
        _bus?.Dispose();
        base.Dispose();
        GC.SuppressFinalize(this);
    }
}
