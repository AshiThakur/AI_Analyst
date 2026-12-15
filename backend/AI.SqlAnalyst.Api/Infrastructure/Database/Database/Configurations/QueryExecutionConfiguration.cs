using AI.SqlAnalyst.Api.Domain.Entities;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;

namespace AI.SqlAnalyst.Api.Infrastructure.Database.Configurations;

public class QueryExecutionConfiguration
    : IEntityTypeConfiguration<QueryExecution>
{
    public void Configure(EntityTypeBuilder<QueryExecution> builder)
    {
        builder.ToTable("query_executions", table =>
        {
            table.HasCheckConstraint(
                "CK_query_executions_attempt",
                "\"AttemptNumber\" >= 1");

            table.HasCheckConstraint(
                "CK_query_executions_execution_time",
                "\"ExecutionTimeMs\" >= 0");

            table.HasCheckConstraint(
                "CK_query_executions_row_count",
                "\"RowCount\" >= 0");
        });

        builder.HasKey(x => x.Id);

        builder.Property(x => x.GeneratedSql)
            .HasColumnType("text")
            .IsRequired();

        builder.Property(x => x.Status)
            .HasConversion<string>()
            .HasMaxLength(30)
            .IsRequired();

        builder.Property(x => x.ErrorMessage)
            .HasMaxLength(2000);

        builder.Property(x => x.CreatedAt)
            .IsRequired();

        builder.HasOne(x => x.Message)
            .WithMany(x => x.QueryExecutions)
            .HasForeignKey(x => x.MessageId)
            .OnDelete(DeleteBehavior.Cascade);

        builder.HasIndex(x => new
        {
            x.MessageId,
            x.AttemptNumber
        })
        .IsUnique();
    }
}