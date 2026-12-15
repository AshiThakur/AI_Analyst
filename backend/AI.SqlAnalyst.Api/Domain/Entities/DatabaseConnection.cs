using AI.SqlAnalyst.Api.Domain.Enums;

namespace AI.SqlAnalyst.Api.Domain.Entities;

public class DatabaseConnection
{
    public Guid Id { get; set; } = Guid.NewGuid();

    public Guid UserId { get; set; }

    public string Name { get; set; } = string.Empty;

    public DatabaseProvider Provider { get; set; }

    public string Host { get; set; } = string.Empty;

    public int Port { get; set; } = 5432;

    public string DatabaseName { get; set; } = string.Empty;

    public string Username { get; set; } = string.Empty;

    public string? SecretReference { get; set; }

    public bool IsActive { get; set; } = true;

    public DateTime CreatedAt { get; set; } = DateTime.UtcNow;

    public DateTime? UpdatedAt { get; set; }

    public User User { get; set; } = null!;

    public ICollection<Conversation> Conversations { get; set; }
    = new List<Conversation>();
}
