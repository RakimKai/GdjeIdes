using GdjeIdes.RabbitMQ;

var builder = Host.CreateApplicationBuilder(args);

var emailOptions = new EmailOptions
{
    SmtpHost = builder.Configuration["Email:SmtpHost"] ?? string.Empty,
    SmtpPort = int.TryParse(builder.Configuration["Email:SmtpPort"], out var port) ? port : 587,
    Username = builder.Configuration["Email:Username"] ?? string.Empty,
    Password = builder.Configuration["Email:Password"] ?? string.Empty,
    FromAddress = builder.Configuration["Email:FromAddress"] ?? "noreply@gdjeides.ba"
};

var rabbitOptions = new RabbitOptions
{
    Host = builder.Configuration["RabbitMQ:Host"] ?? "localhost",
    Username = builder.Configuration["RabbitMQ:Username"] ?? "guest",
    Password = builder.Configuration["RabbitMQ:Password"] ?? "guest"
};

builder.Services.AddSingleton(emailOptions);
builder.Services.AddSingleton(rabbitOptions);
builder.Services.AddSingleton<IEmailSender, EmailSender>();
builder.Services.AddHostedService<Worker>();

var host = builder.Build();
host.Run();
