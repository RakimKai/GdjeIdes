using System.Text;
using GdjeIdes.API;
using GdjeIdes.API.Auth;
using GdjeIdes.API.Filters;
using GdjeIdes.API.Hubs;
using GdjeIdes.Service.Database;
using GdjeIdes.Service.Interfaces;
using GdjeIdes.Service.Services;
using Mapster;
using MapsterMapper;
using Microsoft.AspNetCore.Authentication.JwtBearer;
using Microsoft.EntityFrameworkCore;
using Microsoft.IdentityModel.Tokens;
using Microsoft.OpenApi.Models;

var builder = WebApplication.CreateBuilder(args);

// Add services to the container
builder.Services.AddControllers(options =>
{
    options.Filters.Add<ExceptionFilter>();
});

builder.Services.AddEndpointsApiExplorer();

// Configure Swagger with JWT Auth
builder.Services.AddSwaggerGen(c =>
{
    c.SwaggerDoc("v1", new OpenApiInfo
    {
        Title = "GdjeIdes API",
        Version = "v1",
        Description = "API za aplikaciju Gdje Ideš? - platforma za pronalaženje i kupovinu karata za događaje u BiH"
    });

    c.AddSecurityDefinition("Bearer", new OpenApiSecurityScheme
    {
        Description = "JWT Authorization header. Unesite 'Bearer' [razmak] i zatim vaš token.\n\nPrimjer: \"Bearer eyJhbGciOiJIUzI1NiIs...\"",
        Name = "Authorization",
        In = ParameterLocation.Header,
        Type = SecuritySchemeType.ApiKey,
        Scheme = "Bearer"
    });

    c.AddSecurityRequirement(new OpenApiSecurityRequirement
    {
        {
            new OpenApiSecurityScheme
            {
                Reference = new OpenApiReference
                {
                    Type = ReferenceType.SecurityScheme,
                    Id = "Bearer"
                }
            },
            Array.Empty<string>()
        }
    });
});

// Configure Database
builder.Services.AddDbContext<GdjeIdesContext>(options =>
    options.UseSqlServer(builder.Configuration.GetConnectionString("GdjeIdes")));

// Configure Mapster
var config = TypeAdapterConfig.GlobalSettings;
config.Scan(typeof(Program).Assembly);
builder.Services.AddSingleton(config);
builder.Services.AddScoped<IMapper, ServiceMapper>();

// Configure JWT Authentication
var jwtKey = builder.Configuration["Jwt:Key"] ?? throw new InvalidOperationException("JWT Key not configured");
var jwtIssuer = builder.Configuration["Jwt:Issuer"] ?? "GdjeIdes.API";
var jwtAudience = builder.Configuration["Jwt:Audience"] ?? "GdjeIdes.Clients";

builder.Services.AddAuthentication(options =>
{
    options.DefaultAuthenticateScheme = JwtBearerDefaults.AuthenticationScheme;
    options.DefaultChallengeScheme = JwtBearerDefaults.AuthenticationScheme;
})
.AddJwtBearer(options =>
{
    options.TokenValidationParameters = new TokenValidationParameters
    {
        ValidateIssuer = true,
        ValidateAudience = true,
        ValidateLifetime = true,
        ValidateIssuerSigningKey = true,
        ValidIssuer = jwtIssuer,
        ValidAudience = jwtAudience,
        IssuerSigningKey = new SymmetricSecurityKey(Encoding.UTF8.GetBytes(jwtKey)),
        ClockSkew = TimeSpan.Zero
    };
});

builder.Services.AddAuthorization();

// Register JWT Token Service
builder.Services.AddScoped<IJwtTokenService, JwtTokenService>();

// Register Services
builder.Services.AddScoped<IKorisniciService, KorisniciService>();
builder.Services.AddScoped<IDogadjajiService, DogadjajiService>();
builder.Services.AddScoped<IKategorijeService, KategorijeService>();
builder.Services.AddScoped<IMjestaService, MjestaService>();
builder.Services.AddScoped<IIzvodjaciService, IzvodjaciService>();
builder.Services.AddScoped<IOrganizatoriService, OrganizatoriService>();
builder.Services.AddScoped<ITipoviKarataService, TipoviKarataService>();
builder.Services.AddScoped<INarudzbeService, NarudzbeService>();
builder.Services.AddScoped<IKarteService, KarteService>();
builder.Services.AddSingleton<IQRCodeService, QRCodeService>();
builder.Services.AddScoped<IStripeService, StripeService>();
builder.Services.AddScoped<IObavijestiService, ObavijestiService>();
builder.Services.AddScoped<IRecenzijeService, RecenzijeService>();
builder.Services.AddScoped<IPrijaveService, PrijaveService>();
builder.Services.AddScoped<IPratiteljiService, PratiteljiService>();
builder.Services.AddScoped<IFavoritiService, FavoritiService>();
builder.Services.AddHttpContextAccessor();
builder.Services.AddScoped<INotificationPublisher, NotificationPublisher>();
builder.Services.AddScoped<IRecommenderService, RecommenderService>();
builder.Services.AddScoped<IVijestiService, VijestiService>();
builder.Services.AddScoped<IReportsService, ReportsService>();
builder.Services.AddScoped<IPdfReportService, PdfReportService>();
builder.Services.AddScoped<ICsvReportService, CsvReportService>();

builder.Services.AddSignalR();

// Configure CORS
builder.Services.AddCors(options =>
{
    options.AddPolicy("AllowAll", policy =>
    {
        policy.SetIsOriginAllowed(_ => true)
              .AllowAnyMethod()
              .AllowAnyHeader()
              .AllowCredentials();
    });
});

var app = builder.Build();

// Configure the HTTP request pipeline
if (app.Environment.IsDevelopment())
{
    app.UseSwagger();
    app.UseSwaggerUI(c =>
    {
        c.SwaggerEndpoint("/swagger/v1/swagger.json", "GdjeIdes API v1");
    });
}

app.UseCors("AllowAll");

app.UseAuthentication();
app.UseAuthorization();

app.MapControllers();
app.MapHub<NotificationHub>("/hubs/notifications");

// Auto-migrate database (skip in Test environment koji koristi InMemory)
if (!app.Environment.IsEnvironment("Test"))
{
    using var scope = app.Services.CreateScope();
    var context = scope.ServiceProvider.GetRequiredService<GdjeIdesContext>();
    var logger = scope.ServiceProvider.GetRequiredService<ILogger<Program>>();
    context.Database.Migrate();

    // Auto-seed demo data if DB is empty (C# EF-based seeder)
    await DataSeeder.SeedAsync(context, scope.ServiceProvider, logger);
}

app.Run();

public partial class Program { }
