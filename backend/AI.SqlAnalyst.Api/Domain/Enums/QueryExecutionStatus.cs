namespace AI.SqlAnalyst.Api.Domain.Enums;

public enum QueryExecutionStatus
{
    Pending = 1,
    Running = 2,
    Succeeded = 3,
    Failed = 4,
    Rejected = 5,
    TimedOut = 6,
    Cancelled = 7
}