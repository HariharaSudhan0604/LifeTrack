-- ============================================================
-- LifeTrack — V3 Microservices DB Bootstrap
-- Creates LifeTrack_Main (11 tables) + LifeTrack_Audit (1 table)
-- ============================================================

-- ===== LifeTrack_Main =====
IF DB_ID('LifeTrack_Main') IS NULL
    CREATE DATABASE LifeTrack_Main;
GO

USE LifeTrack_Main;
GO

-- 1. Role
IF OBJECT_ID('dbo.Role','U') IS NULL
CREATE TABLE dbo.Role (
    RoleID    INT IDENTITY(1,1) PRIMARY KEY,
    RoleName  NVARCHAR(100) NOT NULL UNIQUE
);
GO

-- 2. User
IF OBJECT_ID('dbo.[User]','U') IS NULL
CREATE TABLE dbo.[User] (
    UserID        INT IDENTITY(1,1) PRIMARY KEY,
    Name          NVARCHAR(100) NOT NULL,
    RoleID        INT NOT NULL,
    Email         NVARCHAR(150) NOT NULL UNIQUE,
    Phone         NVARCHAR(20)  NULL,
    PasswordHash  NVARCHAR(MAX) NULL,
    IsActive      BIT NOT NULL DEFAULT 1,
    CONSTRAINT FK_User_Role FOREIGN KEY (RoleID) REFERENCES dbo.Role(RoleID)
);
GO

-- 3. Protocol  (includes PhasesJson + InvestigatorID from your friend's modifications)
IF OBJECT_ID('dbo.Protocol','U') IS NULL
CREATE TABLE dbo.Protocol (
    ProtocolID      INT IDENTITY(1,1) PRIMARY KEY,
    Title           NVARCHAR(200) NOT NULL,
    Phase           NVARCHAR(20)  NULL,
    StartDate       DATE          NULL,
    EndDate         DATE          NULL,
    Status          NVARCHAR(50)  NOT NULL DEFAULT 'Draft',
    PhasesJson      NVARCHAR(MAX) NULL,
    InvestigatorID  INT           NULL,
    CONSTRAINT FK_Protocol_Investigator FOREIGN KEY (InvestigatorID) REFERENCES dbo.[User](UserID)
);
GO

-- 4. Site  (includes ProtocolID from your friend's modifications)
IF OBJECT_ID('dbo.Site','U') IS NULL
CREATE TABLE dbo.Site (
    SiteID          INT IDENTITY(1,1) PRIMARY KEY,
    Name            NVARCHAR(510) NOT NULL,
    Location        NVARCHAR(1000) NULL,
    InvestigatorID  INT NULL,
    ProtocolID      INT NULL,
    Status          NVARCHAR(100) NOT NULL DEFAULT 'Active',
    CONSTRAINT FK_Site_Investigator FOREIGN KEY (InvestigatorID) REFERENCES dbo.[User](UserID),
    CONSTRAINT FK_Site_Protocol     FOREIGN KEY (ProtocolID)     REFERENCES dbo.Protocol(ProtocolID)
);
GO

-- 5. Patient  (includes Email, PasswordHash, EnrolledBy from your friend's modifications)
IF OBJECT_ID('dbo.Patient','U') IS NULL
CREATE TABLE dbo.Patient (
    PatientID         INT IDENTITY(1,1) PRIMARY KEY,
    Name              NVARCHAR(100) NOT NULL,
    DOB               DATE          NULL,
    ContactInfo       NVARCHAR(250) NULL,
    EnrollmentStatus  NVARCHAR(50)  NOT NULL DEFAULT 'Screening',
    Email             NVARCHAR(150) NULL,
    PasswordHash      NVARCHAR(MAX) NULL,
    EnrolledBy        INT           NULL,
    CONSTRAINT FK_Patient_EnrolledBy FOREIGN KEY (EnrolledBy) REFERENCES dbo.[User](UserID)
);
GO

-- 6. Visit  (existing structure + SiteID added per pre-split fix)
IF OBJECT_ID('dbo.Visit','U') IS NULL
CREATE TABLE dbo.Visit (
    VisitID     INT IDENTITY(1,1) PRIMARY KEY,
    PatientID   INT NOT NULL,
    ProtocolID  INT NOT NULL,
    SiteID      INT NULL,
    VisitDate   DATETIME2 NOT NULL,
    Status      NVARCHAR(100) NOT NULL DEFAULT 'Scheduled',
    Notes       NVARCHAR(MAX) NULL,
    CONSTRAINT FK_Visit_Patient  FOREIGN KEY (PatientID)  REFERENCES dbo.Patient(PatientID),
    CONSTRAINT FK_Visit_Protocol FOREIGN KEY (ProtocolID) REFERENCES dbo.Protocol(ProtocolID),
    CONSTRAINT FK_Visit_Site     FOREIGN KEY (SiteID)     REFERENCES dbo.Site(SiteID)
);
GO

-- 7. AdverseEvent
IF OBJECT_ID('dbo.AdverseEvent','U') IS NULL
CREATE TABLE dbo.AdverseEvent (
    EventID       INT IDENTITY(1,1) PRIMARY KEY,
    PatientID     INT NOT NULL,
    ProtocolID    INT NOT NULL,
    Description   NVARCHAR(MAX) NOT NULL,
    Severity      NVARCHAR(50)  NOT NULL,
    Status        NVARCHAR(50)  NOT NULL DEFAULT 'Open',
    ReportedDate  DATE NOT NULL DEFAULT CAST(GETDATE() AS DATE),
    CONSTRAINT FK_AE_Patient  FOREIGN KEY (PatientID)  REFERENCES dbo.Patient(PatientID),
    CONSTRAINT FK_AE_Protocol FOREIGN KEY (ProtocolID) REFERENCES dbo.Protocol(ProtocolID)
);
GO

-- 8. Deviation
IF OBJECT_ID('dbo.Deviation','U') IS NULL
CREATE TABLE dbo.Deviation (
    DeviationID  INT IDENTITY(1,1) PRIMARY KEY,
    ProtocolID   INT NOT NULL,
    SiteID       INT NOT NULL,
    Description  NVARCHAR(MAX) NOT NULL,
    Severity     NVARCHAR(50)  NOT NULL,
    Status       NVARCHAR(50)  NOT NULL DEFAULT 'Open',
    CONSTRAINT FK_Deviation_Protocol FOREIGN KEY (ProtocolID) REFERENCES dbo.Protocol(ProtocolID),
    CONSTRAINT FK_Deviation_Site     FOREIGN KEY (SiteID)     REFERENCES dbo.Site(SiteID)
);
GO

-- 9. Document
IF OBJECT_ID('dbo.Document','U') IS NULL
CREATE TABLE dbo.Document (
    DocumentID  INT IDENTITY(1,1) PRIMARY KEY,
    ProtocolID  INT NOT NULL,
    Type        NVARCHAR(100) NOT NULL,
    Version     NVARCHAR(20)  NULL,
    UploadedBy  INT NOT NULL,
    UploadedAt  DATETIME2 NOT NULL DEFAULT GETDATE(),
    Status      NVARCHAR(50)  NOT NULL DEFAULT 'Draft',
    CONSTRAINT FK_Document_Protocol   FOREIGN KEY (ProtocolID) REFERENCES dbo.Protocol(ProtocolID),
    CONSTRAINT FK_Document_UploadedBy FOREIGN KEY (UploadedBy) REFERENCES dbo.[User](UserID)
);
GO

-- 10. Notification
IF OBJECT_ID('dbo.Notification','U') IS NULL
CREATE TABLE dbo.Notification (
    NotificationID  INT IDENTITY(1,1) PRIMARY KEY,
    UserID          INT NOT NULL,
    Message         NVARCHAR(500) NOT NULL,
    Category        NVARCHAR(100) NULL,
    Status          NVARCHAR(50)  NOT NULL DEFAULT 'Unread',
    CreatedDate     DATETIME2 NOT NULL DEFAULT GETDATE(),
    CONSTRAINT FK_Notification_User FOREIGN KEY (UserID) REFERENCES dbo.[User](UserID)
);
GO

-- 11. KpiReport  (restructured per pre-split fix: ScopeType + ProtocolID FK + SiteID FK)
IF OBJECT_ID('dbo.KpiReport','U') IS NULL
CREATE TABLE dbo.KpiReport (
    ReportID       INT IDENTITY(1,1) PRIMARY KEY,
    ScopeType      NVARCHAR(20)  NOT NULL DEFAULT 'Global',  -- Global | Protocol | Site
    ProtocolID     INT           NULL,
    SiteID         INT           NULL,
    Metrics        NVARCHAR(MAX) NULL,
    GeneratedDate  DATE NOT NULL DEFAULT CAST(GETDATE() AS DATE),
    CONSTRAINT FK_Kpi_Protocol FOREIGN KEY (ProtocolID) REFERENCES dbo.Protocol(ProtocolID),
    CONSTRAINT FK_Kpi_Site     FOREIGN KEY (SiteID)     REFERENCES dbo.Site(SiteID),
    CONSTRAINT CK_Kpi_ScopeType CHECK (ScopeType IN ('Global','Protocol','Site'))
);
GO

-- Seed the 6 roles
IF NOT EXISTS (SELECT 1 FROM dbo.Role)
INSERT INTO dbo.Role (RoleName) VALUES
    ('Admin'),
    ('ClinicalTrialManager'),
    ('Investigator'),
    ('Patient'),
    ('RegulatoryOfficer'),
    ('DataManager');
GO

PRINT 'LifeTrack_Main created with 11 tables and 6 seeded roles.';
GO

-- ============================================================
-- ===== LifeTrack_Audit =====
-- ============================================================
IF DB_ID('LifeTrack_Audit') IS NULL
    CREATE DATABASE LifeTrack_Audit;
GO

USE LifeTrack_Audit;
GO

-- AuditLog (no FK to User — User lives in LifeTrack_Main, cross-DB FKs are not supported)
IF OBJECT_ID('dbo.AuditLog','U') IS NULL
CREATE TABLE dbo.AuditLog (
    AuditID    INT IDENTITY(1,1) PRIMARY KEY,
    UserID     INT NOT NULL,
    Action     NVARCHAR(200) NOT NULL,
    EntityName NVARCHAR(100) NULL,
    EntityID   INT NULL,
    Timestamp  DATETIME2 NOT NULL DEFAULT GETDATE()
);
GO

CREATE INDEX IX_AuditLog_UserID    ON dbo.AuditLog (UserID);
CREATE INDEX IX_AuditLog_Timestamp ON dbo.AuditLog (Timestamp);
GO

PRINT 'LifeTrack_Audit created with AuditLog table.';
GO