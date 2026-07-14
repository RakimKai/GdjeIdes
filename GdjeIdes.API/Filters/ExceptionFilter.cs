using GdjeIdes.Model.Exceptions;
using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.Mvc.Filters;

namespace GdjeIdes.API.Filters;

public class ExceptionFilter : ExceptionFilterAttribute
{
    private readonly ILogger<ExceptionFilter> _logger;

    public ExceptionFilter(ILogger<ExceptionFilter> logger)
    {
        _logger = logger;
    }

    public override void OnException(ExceptionContext context)
    {
        if (context.Exception is UserException userException)
        {
            context.Result = new BadRequestObjectResult(new
            {
                errors = new Dictionary<string, string[]>
                {
                    { "error", new[] { userException.Message } }
                }
            });
            context.ExceptionHandled = true;
        }
        else
        {
            _logger.LogError(context.Exception, "Unhandled exception occurred");

            context.Result = new ObjectResult(new
            {
                errors = new Dictionary<string, string[]>
                {
                    { "error", new[] { "Došlo je do greške na serveru. Molimo pokušajte ponovo." } }
                }
            })
            {
                StatusCode = 500
            };
            context.ExceptionHandled = true;
        }
    }
}
