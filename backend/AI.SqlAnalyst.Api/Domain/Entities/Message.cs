using AI.SqlAnalyst.Api.Domain.Enums;

namespace AI.SqlAnalyst.Api.Domain.Entities;

public class Message
{
public Guid Id { get; set; } = Guid.NewGuid();

    public Guid ConversationId { get; set; }

    public MessageRole Role { get; set; }

    public string Content { get; set; } = string.Empty;

    public DateTime CreatedAt { get; set; } = DateTime.UtcNow;

    public Conversation Conversation { get; set; } = null!;

    public ICollection<QueryExecution> QueryExecutions { get; set; }
        = new List<QueryExecution>();
}