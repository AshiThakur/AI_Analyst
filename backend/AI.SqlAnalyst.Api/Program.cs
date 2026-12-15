using AI.SqlAnalyst.Api.Infrastructure.Database;
using Microsoft.EntityFrameworkCore;


var builder = WebApplication.CreateBuilder(args);

// Add services to the container.
builder.Services.AddDbContext<AppDbContext>(options =>
    options.UseNpgsql(builder.Configuration.GetConnectionString("DefaultConnection")));

//CORS
builder.Services.AddCors(options =>
{
    options.AddPolicy("FrontendPolicy", policy =>
    {
        policy
            .WithOrigins("http://localhost:5173")
            .AllowAnyHeader()
            .AllowAnyMethod();
    });
});

// Add services to the container.
// Learn more about configuring OpenAPI at https://aka.ms/aspnet/openapi
builder.Services.AddOpenApi();
builder.Services.AddEndpointsApiExplorer();

var app = builder.Build();

// Configure the HTTP request pipeline.
if (app.Environment.IsDevelopment())
{
    app.MapOpenApi();
}

app.UseCors("FrontendPolicy");

app.MapGet("/api/health", () =>
{
    return Results.Ok(new { status = "Healthy",
    timestamp = DateTime.UtcNow.ToString("o")
     });
});

app.UseHttpsRedirection();

app.MapGet("/api/db-test:", async (AppDbContext dbContext) =>
{
    try
    {
        // Attempt to connect to the database
        await dbContext.Database.CanConnectAsync();
        return Results.Ok(new { status = "Database connection successful" });
    }
    catch (Exception ex)
    {
        return Results.Problem($"Database connection failed: {ex.Message}");
    }
});


app.Run();
