using AI.SqlAnalyst.Api.Domain.Enums;

namespace AI.SqlAnalyst.Api.Domain.Entities;

public class Conversation
{
    public Guid Id { get; set; } = Guid.NewGuid();

    public Guid UserId { get; set; }

    public Guid DatabaseConnectionId { get; set; }

    public string Title { get; set; } = "New Conversation";

    public bool IsArchived { get; set; }

    public DateTime CreatedAt { get; set; } = DateTime.UtcNow;

    public DateTime? UpdatedAt { get; set; }

    public User User { get; set; } = null!;

    public DatabaseConnection DatabaseConnection { get; set; }
        = null!;

    public ICollection<Message> Messages { get; set; }
        = new List<Message>();
}