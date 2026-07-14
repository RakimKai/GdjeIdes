using GdjeIdes.Model.Exceptions;
using GdjeIdes.Model.Models;
using GdjeIdes.Service.Database;
using Microsoft.Extensions.DependencyInjection;

namespace GdjeIdes.Service.StateMachine;

public abstract class BaseNarudzbaState
{
    protected readonly IServiceProvider ServiceProvider;
    protected GdjeIdesContext Context => ServiceProvider.GetRequiredService<GdjeIdesContext>();

    protected BaseNarudzbaState(IServiceProvider serviceProvider)
    {
        ServiceProvider = serviceProvider;
    }

    public virtual Task<Narudzbe> PotvrdiPlacanjeAsync(Narudzbe narudzba, string? sessionId, string? paymentIntentId)
        => throw new UserException($"Ne možete potvrditi plaćanje za narudžbu u statusu '{narudzba.Status}'.");

    public virtual Task<Narudzbe> RefundirajAsync(Narudzbe narudzba)
        => throw new UserException($"Ne možete refundirati narudžbu u statusu '{narudzba.Status}'.");

    public virtual Task<Narudzbe> OtkaziAsync(Narudzbe narudzba)
        => throw new UserException($"Ne možete otkazati narudžbu u statusu '{narudzba.Status}'.");

    public static BaseNarudzbaState Create(IServiceProvider sp, string status) => status switch
    {
        "Pending" => new PendingState(sp),
        "Paid" => new PaidState(sp),
        "Refunded" => new RefundedState(sp),
        "Cancelled" => new CancelledState(sp),
        _ => throw new UserException($"Nepoznat status narudžbe: {status}")
    };
}
