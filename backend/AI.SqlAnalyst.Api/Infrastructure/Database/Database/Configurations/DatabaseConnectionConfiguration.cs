using AI.SqlAnalyst.Api.Domain.Entities;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;

namespace AI.SqlAnalyst.Api.Infrastructure.Database.Configurations;

public class DatabaseConnectionConfiguration
    : IEntityTypeConfiguration<DatabaseConnection>
{
    public void Configure(EntityTypeBuilder<DatabaseConnection> builder)
    {
        builder.ToTable("database_connections");

        builder.HasKey(x => x.Id);

        builder.Property(x => x.Name)
            .IsRequired()
            .HasMaxLength(100);

        builder.Property(x => x.Provider)
            .HasConversion<string>()
            .HasMaxLength(30)
            .IsRequired();

        builder.Property(x => x.Host)
            .IsRequired()
            .HasMaxLength(255);

        builder.Property(x => x.DatabaseName)
            .IsRequired()
            .HasMaxLength(128);

        builder.Property(x => x.Username)
            .IsRequired()
            .HasMaxLength(128);

        builder.Property(x => x.SecretReference)
            .HasMaxLength(500);

        builder.HasOne(x => x.User)
            .WithMany(x => x.DatabaseConnections)
            .HasForeignKey(x => x.UserId)
            .OnDelete(DeleteBehavior.Restrict);

        builder.HasIndex(x => new { x.UserId, x.Name })
            .IsUnique();
    }
}
