namespace LifeTrack.Shared.Constants;

public static class ProtocolStatus
{
    public const string Draft = "Draft";
    public const string Active = "Active";
    public const string Completed = "Completed";
    public const string Archived = "Archived";
}

public static class SiteStatus
{
    public const string Active = "Active";
    public const string Inactive = "Inactive";
    public const string Closed = "Closed";
}

public static class EnrollmentStatus
{
    public const string Screening = "Screening";
    public const string Enrolled = "Enrolled";
    public const string Withdrawn = "Withdrawn";
    public const string Completed = "Completed";
}

public static class VisitStatus
{
    public const string Scheduled = "Scheduled";
    public const string Completed = "Completed";
    public const string Missed = "Missed";
}

public static class AdverseEventSeverity
{
    public const string Mild = "Mild";
    public const string Moderate = "Moderate";
    public const string Severe = "Severe";
    public const string LifeThreatening = "Life-threatening";
}

public static class AdverseEventStatus
{
    public const string Open = "Open";
    public const string UnderReview = "Under Review";
    public const string Resolved = "Resolved";
    public const string Escalated = "Escalated";
}

public static class DocumentStatus
{
    public const string Draft = "Draft";
    public const string Approved = "Approved";
    public const string Superseded = "Superseded";
}

public static class NotificationStatus
{
    public const string Unread = "Unread";
    public const string Read = "Read";
    public const string Dismissed = "Dismissed";
}