using GdjeIdes.Model.Messages;

namespace GdjeIdes.Service.Interfaces;

public interface IEmailPublisher
{
    Task PublishAsync(EmailMessage message);
}
