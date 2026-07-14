using GdjeIdes.Model.Messages;
using MailKit.Net.Smtp;
using MailKit.Security;
using MimeKit;

namespace GdjeIdes.RabbitMQ;

public interface IEmailSender
{
    Task SendAsync(EmailMessage message, CancellationToken ct = default);
}

public class EmailSender : IEmailSender
{
    private readonly EmailOptions _opts;
    private readonly ILogger<EmailSender> _logger;

    public EmailSender(EmailOptions opts, ILogger<EmailSender> logger)
    {
        _opts = opts;
        _logger = logger;
    }

    public async Task SendAsync(EmailMessage message, CancellationToken ct = default)
    {
        var mime = new MimeMessage();
        mime.From.Add(MailboxAddress.Parse(_opts.FromAddress));
        mime.To.Add(MailboxAddress.Parse(message.To));
        mime.Subject = message.Subject;

        var builder = new BodyBuilder();
        if (message.IsHtml) builder.HtmlBody = message.Body;
        else builder.TextBody = message.Body;

        foreach (var att in message.Attachments)
            builder.Attachments.Add(att.FileName, att.Content, ContentType.Parse(att.MimeType));

        mime.Body = builder.ToMessageBody();

        if (string.IsNullOrWhiteSpace(_opts.SmtpHost))
        {
            _logger.LogInformation("SMTP host nije konfiguriran, simuliram slanje: {Subject} -> {To}", message.Subject, message.To);
            return;
        }

        using var client = new SmtpClient();
        await client.ConnectAsync(_opts.SmtpHost, _opts.SmtpPort,
            _opts.SmtpPort == 465 ? SecureSocketOptions.SslOnConnect : SecureSocketOptions.StartTlsWhenAvailable, ct);

        if (!string.IsNullOrWhiteSpace(_opts.Username))
            await client.AuthenticateAsync(_opts.Username, _opts.Password, ct);

        await client.SendAsync(mime, ct);
        await client.DisconnectAsync(true, ct);
    }
}

public class EmailOptions
{
    public string SmtpHost { get; set; } = string.Empty;
    public int SmtpPort { get; set; } = 587;
    public string Username { get; set; } = string.Empty;
    public string Password { get; set; } = string.Empty;
    public string FromAddress { get; set; } = "noreply@gdjeides.ba";
}

public class RabbitOptions
{
    public string Host { get; set; } = "localhost";
    public string Username { get; set; } = "guest";
    public string Password { get; set; } = "guest";
}
