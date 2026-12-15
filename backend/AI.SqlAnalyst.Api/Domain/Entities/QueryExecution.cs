using AI.SqlAnalyst.Api.Domain.Enums;

namespace AI.SqlAnalyst.Api.Domain.Entities;

public class QueryExecution
{
    public Guid Id { get; set; } = Guid.NewGuid();

    public Guid MessageId { get; set; }

    public string GeneratedSql { get; set; } = string.Empty;

    public QueryExecutionStatus Status { get; set; }
        = QueryExecutionStatus.Pending;

    public int AttemptNumber { get; set; } = 1;

    public long? ExecutionTimeMs { get; set; }

    public int? RowCount { get; set; }

    public string? ErrorMessage { get; set; }

    public DateTime CreatedAt { get; set; } = DateTime.UtcNow;

    public DateTime? CompletedAt { get; set; }

    public Message Message { get; set; } = null!;
}