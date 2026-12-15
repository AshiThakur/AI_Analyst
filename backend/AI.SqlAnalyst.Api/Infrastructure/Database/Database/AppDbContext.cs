using AI.SqlAnalyst.Api.Domain.Entities;
using Microsoft.EntityFrameworkCore;

namespace AI.SqlAnalyst.Api.Infrastructure.Database;

public class AppDbContext : DbContext
{
       public AppDbContext(DbContextOptions<AppDbContext> options)
        : base(options)
    {
    }

    public DbSet<User> Users => Set<User>();

    public DbSet<DatabaseConnection> DatabaseConnections
        => Set<DatabaseConnection>();

    public DbSet<Conversation> Conversations => Set<Conversation>();
    
    public DbSet<Message> Messages => Set<Message>();

    public DbSet<QueryExecution> QueryExecutions => Set<QueryExecution>();
    

    protected override void OnModelCreating(ModelBuilder modelBuilder)
    {
        base.OnModelCreating(modelBuilder);

        modelBuilder.ApplyConfigurationsFromAssembly(
            typeof(AppDbContext).Assembly);
    }
}