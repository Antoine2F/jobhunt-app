-- Généré par scripts/gen-schema.ts : ne pas modifier à la main.
-- Idempotent : crée les tables et colonnes manquantes.

IF OBJECT_ID(N'dbo.[companies]', N'U') IS NULL
CREATE TABLE dbo.[companies] (
  id NVARCHAR(36) NOT NULL PRIMARY KEY,
  created_at DATETIMEOFFSET NOT NULL,
  updated_at DATETIMEOFFSET NOT NULL
);
IF COL_LENGTH(N'dbo.[companies]', N'name') IS NULL ALTER TABLE dbo.[companies] ADD [name] NVARCHAR(200) NULL;
IF COL_LENGTH(N'dbo.[companies]', N'sector') IS NULL ALTER TABLE dbo.[companies] ADD [sector] NVARCHAR(120) NULL;
IF COL_LENGTH(N'dbo.[companies]', N'size') IS NULL ALTER TABLE dbo.[companies] ADD [size] NVARCHAR(60) NULL;
IF COL_LENGTH(N'dbo.[companies]', N'website') IS NULL ALTER TABLE dbo.[companies] ADD [website] NVARCHAR(400) NULL;
IF COL_LENGTH(N'dbo.[companies]', N'description') IS NULL ALTER TABLE dbo.[companies] ADD [description] NVARCHAR(MAX) NULL;
IF COL_LENGTH(N'dbo.[companies]', N'funding') IS NULL ALTER TABLE dbo.[companies] ADD [funding] NVARCHAR(200) NULL;
IF COL_LENGTH(N'dbo.[companies]', N'market') IS NULL ALTER TABLE dbo.[companies] ADD [market] NVARCHAR(20) NULL;
IF COL_LENGTH(N'dbo.[companies]', N'headquarters') IS NULL ALTER TABLE dbo.[companies] ADD [headquarters] NVARCHAR(200) NULL;
IF COL_LENGTH(N'dbo.[companies]', N'dev_offices') IS NULL ALTER TABLE dbo.[companies] ADD [dev_offices] NVARCHAR(400) NULL;
IF COL_LENGTH(N'dbo.[companies]', N'founders_nationality') IS NULL ALTER TABLE dbo.[companies] ADD [founders_nationality] NVARCHAR(200) NULL;
IF COL_LENGTH(N'dbo.[companies]', N'capital_origin') IS NULL ALTER TABLE dbo.[companies] ADD [capital_origin] NVARCHAR(400) NULL;
IF COL_LENGTH(N'dbo.[companies]', N'knowledge_path') IS NULL ALTER TABLE dbo.[companies] ADD [knowledge_path] NVARCHAR(400) NULL;
IF COL_LENGTH(N'dbo.[companies]', N'notes') IS NULL ALTER TABLE dbo.[companies] ADD [notes] NVARCHAR(MAX) NULL;
GO

IF OBJECT_ID(N'dbo.[offers]', N'U') IS NULL
CREATE TABLE dbo.[offers] (
  id NVARCHAR(36) NOT NULL PRIMARY KEY,
  created_at DATETIMEOFFSET NOT NULL,
  updated_at DATETIMEOFFSET NOT NULL
);
IF COL_LENGTH(N'dbo.[offers]', N'company_id') IS NULL ALTER TABLE dbo.[offers] ADD [company_id] NVARCHAR(36) NULL;
IF COL_LENGTH(N'dbo.[offers]', N'title') IS NULL ALTER TABLE dbo.[offers] ADD [title] NVARCHAR(300) NULL;
IF COL_LENGTH(N'dbo.[offers]', N'location') IS NULL ALTER TABLE dbo.[offers] ADD [location] NVARCHAR(200) NULL;
IF COL_LENGTH(N'dbo.[offers]', N'remote') IS NULL ALTER TABLE dbo.[offers] ADD [remote] NVARCHAR(120) NULL;
IF COL_LENGTH(N'dbo.[offers]', N'contract') IS NULL ALTER TABLE dbo.[offers] ADD [contract] NVARCHAR(60) NULL;
IF COL_LENGTH(N'dbo.[offers]', N'salary') IS NULL ALTER TABLE dbo.[offers] ADD [salary] NVARCHAR(120) NULL;
IF COL_LENGTH(N'dbo.[offers]', N'source') IS NULL ALTER TABLE dbo.[offers] ADD [source] NVARCHAR(20) NULL;
IF COL_LENGTH(N'dbo.[offers]', N'source_detail') IS NULL ALTER TABLE dbo.[offers] ADD [source_detail] NVARCHAR(200) NULL;
IF COL_LENGTH(N'dbo.[offers]', N'url') IS NULL ALTER TABLE dbo.[offers] ADD [url] NVARCHAR(1000) NULL;
IF COL_LENGTH(N'dbo.[offers]', N'url_key') IS NULL ALTER TABLE dbo.[offers] ADD [url_key] NVARCHAR(400) NULL;
IF COL_LENGTH(N'dbo.[offers]', N'description') IS NULL ALTER TABLE dbo.[offers] ADD [description] NVARCHAR(MAX) NULL;
IF COL_LENGTH(N'dbo.[offers]', N'status') IS NULL ALTER TABLE dbo.[offers] ADD [status] NVARCHAR(20) NULL;
IF COL_LENGTH(N'dbo.[offers]', N'approach') IS NULL ALTER TABLE dbo.[offers] ADD [approach] NVARCHAR(20) NULL;
IF COL_LENGTH(N'dbo.[offers]', N'score') IS NULL ALTER TABLE dbo.[offers] ADD [score] INT NULL;
IF COL_LENGTH(N'dbo.[offers]', N'score_reason') IS NULL ALTER TABLE dbo.[offers] ADD [score_reason] NVARCHAR(MAX) NULL;
IF COL_LENGTH(N'dbo.[offers]', N'score_details') IS NULL ALTER TABLE dbo.[offers] ADD [score_details] NVARCHAR(MAX) NULL;
IF COL_LENGTH(N'dbo.[offers]', N'decision_note') IS NULL ALTER TABLE dbo.[offers] ADD [decision_note] NVARCHAR(MAX) NULL;
IF COL_LENGTH(N'dbo.[offers]', N'received_at') IS NULL ALTER TABLE dbo.[offers] ADD [received_at] DATETIMEOFFSET NULL;
IF COL_LENGTH(N'dbo.[offers]', N'cover_letter_url') IS NULL ALTER TABLE dbo.[offers] ADD [cover_letter_url] NVARCHAR(1000) NULL;
IF COL_LENGTH(N'dbo.[offers]', N'notion_url') IS NULL ALTER TABLE dbo.[offers] ADD [notion_url] NVARCHAR(1000) NULL;
IF COL_LENGTH(N'dbo.[offers]', N'cv_url') IS NULL ALTER TABLE dbo.[offers] ADD [cv_url] NVARCHAR(1000) NULL;
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'ix_offers_status') CREATE INDEX ix_offers_status ON dbo.[offers] ([status]);
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'ix_offers_company_id') CREATE INDEX ix_offers_company_id ON dbo.[offers] ([company_id]);
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'ix_offers_url_key') CREATE INDEX ix_offers_url_key ON dbo.[offers] ([url_key]);
GO

IF OBJECT_ID(N'dbo.[processes]', N'U') IS NULL
CREATE TABLE dbo.[processes] (
  id NVARCHAR(36) NOT NULL PRIMARY KEY,
  created_at DATETIMEOFFSET NOT NULL,
  updated_at DATETIMEOFFSET NOT NULL
);
IF COL_LENGTH(N'dbo.[processes]', N'offer_id') IS NULL ALTER TABLE dbo.[processes] ADD [offer_id] NVARCHAR(36) NULL;
IF COL_LENGTH(N'dbo.[processes]', N'stage') IS NULL ALTER TABLE dbo.[processes] ADD [stage] NVARCHAR(20) NULL;
IF COL_LENGTH(N'dbo.[processes]', N'outcome') IS NULL ALTER TABLE dbo.[processes] ADD [outcome] NVARCHAR(20) NULL;
IF COL_LENGTH(N'dbo.[processes]', N'next_step') IS NULL ALTER TABLE dbo.[processes] ADD [next_step] NVARCHAR(300) NULL;
IF COL_LENGTH(N'dbo.[processes]', N'next_step_date') IS NULL ALTER TABLE dbo.[processes] ADD [next_step_date] DATE NULL;
IF COL_LENGTH(N'dbo.[processes]', N'contact_name') IS NULL ALTER TABLE dbo.[processes] ADD [contact_name] NVARCHAR(200) NULL;
IF COL_LENGTH(N'dbo.[processes]', N'notes') IS NULL ALTER TABLE dbo.[processes] ADD [notes] NVARCHAR(MAX) NULL;
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'ix_processes_offer_id') CREATE INDEX ix_processes_offer_id ON dbo.[processes] ([offer_id]);
GO

IF OBJECT_ID(N'dbo.[interviews]', N'U') IS NULL
CREATE TABLE dbo.[interviews] (
  id NVARCHAR(36) NOT NULL PRIMARY KEY,
  created_at DATETIMEOFFSET NOT NULL,
  updated_at DATETIMEOFFSET NOT NULL
);
IF COL_LENGTH(N'dbo.[interviews]', N'process_id') IS NULL ALTER TABLE dbo.[interviews] ADD [process_id] NVARCHAR(36) NULL;
IF COL_LENGTH(N'dbo.[interviews]', N'position') IS NULL ALTER TABLE dbo.[interviews] ADD [position] INT NULL;
IF COL_LENGTH(N'dbo.[interviews]', N'result') IS NULL ALTER TABLE dbo.[interviews] ADD [result] NVARCHAR(20) NULL;
IF COL_LENGTH(N'dbo.[interviews]', N'scheduled_at') IS NULL ALTER TABLE dbo.[interviews] ADD [scheduled_at] DATETIMEOFFSET NULL;
IF COL_LENGTH(N'dbo.[interviews]', N'kind') IS NULL ALTER TABLE dbo.[interviews] ADD [kind] NVARCHAR(80) NULL;
IF COL_LENGTH(N'dbo.[interviews]', N'interviewers') IS NULL ALTER TABLE dbo.[interviews] ADD [interviewers] NVARCHAR(400) NULL;
IF COL_LENGTH(N'dbo.[interviews]', N'status') IS NULL ALTER TABLE dbo.[interviews] ADD [status] NVARCHAR(20) NULL;
IF COL_LENGTH(N'dbo.[interviews]', N'prep_path') IS NULL ALTER TABLE dbo.[interviews] ADD [prep_path] NVARCHAR(400) NULL;
IF COL_LENGTH(N'dbo.[interviews]', N'notes') IS NULL ALTER TABLE dbo.[interviews] ADD [notes] NVARCHAR(MAX) NULL;
IF COL_LENGTH(N'dbo.[interviews]', N'outcome') IS NULL ALTER TABLE dbo.[interviews] ADD [outcome] NVARCHAR(MAX) NULL;
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'ix_interviews_process_id') CREATE INDEX ix_interviews_process_id ON dbo.[interviews] ([process_id]);
GO

IF OBJECT_ID(N'dbo.[people]', N'U') IS NULL
CREATE TABLE dbo.[people] (
  id NVARCHAR(36) NOT NULL PRIMARY KEY,
  created_at DATETIMEOFFSET NOT NULL,
  updated_at DATETIMEOFFSET NOT NULL
);
IF COL_LENGTH(N'dbo.[people]', N'name') IS NULL ALTER TABLE dbo.[people] ADD [name] NVARCHAR(200) NULL;
IF COL_LENGTH(N'dbo.[people]', N'company_id') IS NULL ALTER TABLE dbo.[people] ADD [company_id] NVARCHAR(36) NULL;
IF COL_LENGTH(N'dbo.[people]', N'company_name') IS NULL ALTER TABLE dbo.[people] ADD [company_name] NVARCHAR(200) NULL;
IF COL_LENGTH(N'dbo.[people]', N'role') IS NULL ALTER TABLE dbo.[people] ADD [role] NVARCHAR(200) NULL;
IF COL_LENGTH(N'dbo.[people]', N'past_companies') IS NULL ALTER TABLE dbo.[people] ADD [past_companies] NVARCHAR(600) NULL;
IF COL_LENGTH(N'dbo.[people]', N'linkedin_url') IS NULL ALTER TABLE dbo.[people] ADD [linkedin_url] NVARCHAR(400) NULL;
IF COL_LENGTH(N'dbo.[people]', N'email') IS NULL ALTER TABLE dbo.[people] ADD [email] NVARCHAR(200) NULL;
IF COL_LENGTH(N'dbo.[people]', N'phone') IS NULL ALTER TABLE dbo.[people] ADD [phone] NVARCHAR(40) NULL;
IF COL_LENGTH(N'dbo.[people]', N'strength') IS NULL ALTER TABLE dbo.[people] ADD [strength] INT NULL;
IF COL_LENGTH(N'dbo.[people]', N'tags') IS NULL ALTER TABLE dbo.[people] ADD [tags] NVARCHAR(400) NULL;
IF COL_LENGTH(N'dbo.[people]', N'notes') IS NULL ALTER TABLE dbo.[people] ADD [notes] NVARCHAR(MAX) NULL;
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'ix_people_company_id') CREATE INDEX ix_people_company_id ON dbo.[people] ([company_id]);
GO

IF OBJECT_ID(N'dbo.[meetings]', N'U') IS NULL
CREATE TABLE dbo.[meetings] (
  id NVARCHAR(36) NOT NULL PRIMARY KEY,
  created_at DATETIMEOFFSET NOT NULL,
  updated_at DATETIMEOFFSET NOT NULL
);
IF COL_LENGTH(N'dbo.[meetings]', N'person_id') IS NULL ALTER TABLE dbo.[meetings] ADD [person_id] NVARCHAR(36) NULL;
IF COL_LENGTH(N'dbo.[meetings]', N'status') IS NULL ALTER TABLE dbo.[meetings] ADD [status] NVARCHAR(20) NULL;
IF COL_LENGTH(N'dbo.[meetings]', N'planned_at') IS NULL ALTER TABLE dbo.[meetings] ADD [planned_at] DATETIMEOFFSET NULL;
IF COL_LENGTH(N'dbo.[meetings]', N'topic') IS NULL ALTER TABLE dbo.[meetings] ADD [topic] NVARCHAR(300) NULL;
IF COL_LENGTH(N'dbo.[meetings]', N'offer_id') IS NULL ALTER TABLE dbo.[meetings] ADD [offer_id] NVARCHAR(36) NULL;
IF COL_LENGTH(N'dbo.[meetings]', N'outcome') IS NULL ALTER TABLE dbo.[meetings] ADD [outcome] NVARCHAR(MAX) NULL;
IF COL_LENGTH(N'dbo.[meetings]', N'next_actions') IS NULL ALTER TABLE dbo.[meetings] ADD [next_actions] NVARCHAR(MAX) NULL;
IF COL_LENGTH(N'dbo.[meetings]', N'source') IS NULL ALTER TABLE dbo.[meetings] ADD [source] NVARCHAR(300) NULL;
IF COL_LENGTH(N'dbo.[meetings]', N'source_meeting_id') IS NULL ALTER TABLE dbo.[meetings] ADD [source_meeting_id] NVARCHAR(36) NULL;
IF COL_LENGTH(N'dbo.[meetings]', N'suggested_contacts') IS NULL ALTER TABLE dbo.[meetings] ADD [suggested_contacts] NVARCHAR(MAX) NULL;
IF COL_LENGTH(N'dbo.[meetings]', N'notion_url') IS NULL ALTER TABLE dbo.[meetings] ADD [notion_url] NVARCHAR(1000) NULL;
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'ix_meetings_person_id') CREATE INDEX ix_meetings_person_id ON dbo.[meetings] ([person_id]);
GO

IF OBJECT_ID(N'dbo.[introductions]', N'U') IS NULL
CREATE TABLE dbo.[introductions] (
  id NVARCHAR(36) NOT NULL PRIMARY KEY,
  created_at DATETIMEOFFSET NOT NULL,
  updated_at DATETIMEOFFSET NOT NULL
);
IF COL_LENGTH(N'dbo.[introductions]', N'introducer_id') IS NULL ALTER TABLE dbo.[introductions] ADD [introducer_id] NVARCHAR(36) NULL;
IF COL_LENGTH(N'dbo.[introductions]', N'introduced_id') IS NULL ALTER TABLE dbo.[introductions] ADD [introduced_id] NVARCHAR(36) NULL;
IF COL_LENGTH(N'dbo.[introductions]', N'target_company_id') IS NULL ALTER TABLE dbo.[introductions] ADD [target_company_id] NVARCHAR(36) NULL;
IF COL_LENGTH(N'dbo.[introductions]', N'offer_id') IS NULL ALTER TABLE dbo.[introductions] ADD [offer_id] NVARCHAR(36) NULL;
IF COL_LENGTH(N'dbo.[introductions]', N'status') IS NULL ALTER TABLE dbo.[introductions] ADD [status] NVARCHAR(20) NULL;
IF COL_LENGTH(N'dbo.[introductions]', N'notes') IS NULL ALTER TABLE dbo.[introductions] ADD [notes] NVARCHAR(MAX) NULL;
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'ix_introductions_introducer_id') CREATE INDEX ix_introductions_introducer_id ON dbo.[introductions] ([introducer_id]);
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'ix_introductions_introduced_id') CREATE INDEX ix_introductions_introduced_id ON dbo.[introductions] ([introduced_id]);
GO

IF OBJECT_ID(N'dbo.[duplicate_dismissals]', N'U') IS NULL
CREATE TABLE dbo.[duplicate_dismissals] (
  id NVARCHAR(36) NOT NULL PRIMARY KEY,
  created_at DATETIMEOFFSET NOT NULL,
  updated_at DATETIMEOFFSET NOT NULL
);
IF COL_LENGTH(N'dbo.[duplicate_dismissals]', N'offer_a') IS NULL ALTER TABLE dbo.[duplicate_dismissals] ADD [offer_a] NVARCHAR(36) NULL;
IF COL_LENGTH(N'dbo.[duplicate_dismissals]', N'offer_b') IS NULL ALTER TABLE dbo.[duplicate_dismissals] ADD [offer_b] NVARCHAR(36) NULL;
GO

IF OBJECT_ID(N'dbo.[ingested_messages]', N'U') IS NULL
CREATE TABLE dbo.[ingested_messages] (
  id NVARCHAR(36) NOT NULL PRIMARY KEY,
  created_at DATETIMEOFFSET NOT NULL,
  updated_at DATETIMEOFFSET NOT NULL
);
IF COL_LENGTH(N'dbo.[ingested_messages]', N'message_id') IS NULL ALTER TABLE dbo.[ingested_messages] ADD [message_id] NVARCHAR(400) NULL;
IF COL_LENGTH(N'dbo.[ingested_messages]', N'source') IS NULL ALTER TABLE dbo.[ingested_messages] ADD [source] NVARCHAR(20) NULL;
IF COL_LENGTH(N'dbo.[ingested_messages]', N'offers_found') IS NULL ALTER TABLE dbo.[ingested_messages] ADD [offers_found] INT NULL;
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'ix_ingested_messages_message_id') CREATE INDEX ix_ingested_messages_message_id ON dbo.[ingested_messages] ([message_id]);
GO

UPDATE dbo.[offers] SET status = N'validated', updated_at = SYSDATETIMEOFFSET() WHERE status = N'interesting';
GO

DELETE FROM dbo.[introductions]
  WHERE introducer_id IN (SELECT id FROM dbo.[people] WHERE (name COLLATE Latin1_General_CI_AI LIKE N'%chabert%' OR name COLLATE Latin1_General_CI_AI LIKE N'%LHH%' OR company_name COLLATE Latin1_General_CI_AI LIKE N'%LHH%' OR tags COLLATE Latin1_General_CI_AI LIKE N'%LHH%'))
     OR introduced_id IN (SELECT id FROM dbo.[people] WHERE (name COLLATE Latin1_General_CI_AI LIKE N'%chabert%' OR name COLLATE Latin1_General_CI_AI LIKE N'%LHH%' OR company_name COLLATE Latin1_General_CI_AI LIKE N'%LHH%' OR tags COLLATE Latin1_General_CI_AI LIKE N'%LHH%'));
DELETE FROM dbo.[meetings]
  WHERE person_id IN (SELECT id FROM dbo.[people] WHERE (name COLLATE Latin1_General_CI_AI LIKE N'%chabert%' OR name COLLATE Latin1_General_CI_AI LIKE N'%LHH%' OR company_name COLLATE Latin1_General_CI_AI LIKE N'%LHH%' OR tags COLLATE Latin1_General_CI_AI LIKE N'%LHH%'))
     OR topic COLLATE Latin1_General_CI_AI LIKE N'%chabert%' OR topic COLLATE Latin1_General_CI_AI LIKE N'%LHH%';
DELETE FROM dbo.[people] WHERE (name COLLATE Latin1_General_CI_AI LIKE N'%chabert%' OR name COLLATE Latin1_General_CI_AI LIKE N'%LHH%' OR company_name COLLATE Latin1_General_CI_AI LIKE N'%LHH%' OR tags COLLATE Latin1_General_CI_AI LIKE N'%LHH%');
GO

DECLARE @dst NVARCHAR(36) = (SELECT TOP 1 id FROM dbo.[people] WHERE name COLLATE Latin1_General_CI_AI LIKE N'%Guillaume de Crevoisier%' ORDER BY created_at);
DECLARE @src NVARCHAR(36);
WHILE 1 = 1
BEGIN
  SET @src = (SELECT TOP 1 id FROM dbo.[people]
    WHERE id <> ISNULL(@dst, N'')
      AND (RTRIM(name) COLLATE Latin1_General_CI_AI = N'Guillaume de Crev' OR RTRIM(name) COLLATE Latin1_General_CI_AI LIKE N'Guillaume de Crev[ .(,]%' OR name COLLATE Latin1_General_CI_AI LIKE N'%Guillaume de Crevoisier%')
    ORDER BY created_at);
  IF @src IS NULL BREAK;
  IF @dst IS NULL
  BEGIN
    UPDATE dbo.[people] SET name = N'Guillaume de Crevoisier', updated_at = SYSDATETIMEOFFSET() WHERE id = @src;
    SET @dst = @src;
    CONTINUE;
  END
  UPDATE d SET
    company_id = COALESCE(d.company_id, s.company_id),
    company_name = COALESCE(d.company_name, s.company_name),
    role = COALESCE(d.role, s.role),
    past_companies = COALESCE(d.past_companies, s.past_companies),
    linkedin_url = COALESCE(d.linkedin_url, s.linkedin_url),
    email = COALESCE(d.email, s.email),
    phone = COALESCE(d.phone, s.phone),
    strength = CASE WHEN ISNULL(s.strength, 0) > ISNULL(d.strength, 0) THEN s.strength ELSE d.strength END,
    tags = COALESCE(d.tags, s.tags),
    notes = CASE WHEN s.notes IS NULL THEN d.notes WHEN d.notes IS NULL THEN s.notes ELSE d.notes + NCHAR(10) + s.notes END,
    updated_at = SYSDATETIMEOFFSET()
  FROM dbo.[people] d JOIN dbo.[people] s ON s.id = @src
  WHERE d.id = @dst;
  UPDATE dbo.[meetings] SET person_id = @dst, updated_at = SYSDATETIMEOFFSET() WHERE person_id = @src;
  UPDATE dbo.[introductions] SET introducer_id = @dst, updated_at = SYSDATETIMEOFFSET() WHERE introducer_id = @src;
  UPDATE dbo.[introductions] SET introduced_id = @dst, updated_at = SYSDATETIMEOFFSET() WHERE introduced_id = @src;
  DELETE FROM dbo.[people] WHERE id = @src;
END
GO

;WITH t AS (
  SELECT TOP 1 m.* FROM dbo.[meetings] m JOIN dbo.[people] p ON p.id = m.person_id
  WHERE p.name COLLATE Latin1_General_CI_AI LIKE N'%Isabelle Tanchou%' AND m.status <> N'cancelled'
    AND NOT EXISTS (SELECT 1 FROM dbo.[meetings] x WHERE x.person_id = m.person_id AND x.suggested_contacts IS NOT NULL)
  ORDER BY CASE WHEN CAST(m.planned_at AS date) = '2026-11-12' THEN 0 ELSE 1 END, CASE WHEN m.planned_at <= SYSDATETIMEOFFSET() THEN 0 ELSE 1 END, m.planned_at DESC
)
UPDATE t SET suggested_contacts = N'Dominique Pfeiffer (X95, Google) ; JC Asvergas (président du groupe X IT Digital, orthographe à vérifier). Groupes : OSE78, AVARAP, ACT, X IT Digital.', updated_at = SYSDATETIMEOFFSET();
;WITH t AS (
  SELECT TOP 1 m.* FROM dbo.[meetings] m JOIN dbo.[people] p ON p.id = m.person_id
  WHERE p.name COLLATE Latin1_General_CI_AI LIKE N'%Grégoire de Belnay%' AND m.status <> N'cancelled'
    AND NOT EXISTS (SELECT 1 FROM dbo.[meetings] x WHERE x.person_id = m.person_id AND x.suggested_contacts IS NOT NULL)
  ORDER BY CASE WHEN m.planned_at <= SYSDATETIMEOFFSET() THEN 0 ELSE 1 END, m.planned_at DESC
)
UPDATE t SET suggested_contacts = N'Albert Meige (Arthur D. Little, Blue Shift) en priorité ; Christophe Salomon (X94, COMEX Thales) ; Florent Maillarbeau (Comand AI) ; plus tard Antoine de Braquilanges (Helsing Paris).', updated_at = SYSDATETIMEOFFSET();
;WITH t AS (
  SELECT TOP 1 m.* FROM dbo.[meetings] m JOIN dbo.[people] p ON p.id = m.person_id
  WHERE p.name COLLATE Latin1_General_CI_AI LIKE N'%Sylvain Chambon%' AND m.status <> N'cancelled'
    AND NOT EXISTS (SELECT 1 FROM dbo.[meetings] x WHERE x.person_id = m.person_id AND x.suggested_contacts IS NOT NULL)
  ORDER BY CASE WHEN m.planned_at <= SYSDATETIMEOFFSET() THEN 0 ELSE 1 END, m.planned_at DESC
)
UPDATE t SET suggested_contacts = N'Guillaume Coffin (X95, Agvise) en premier, de sa part ; Jean-David Niclet (X97, VC) ; Antoine Collin (PM, Accenture) ; Sophie Monnier et Karim Méguin (X97) du groupe XIA ; David Cortés (AI Evidence) ; François Sterrin (X97, Datacat).', updated_at = SYSDATETIMEOFFSET();
;WITH t AS (
  SELECT TOP 1 m.* FROM dbo.[meetings] m JOIN dbo.[people] p ON p.id = m.person_id
  WHERE p.name COLLATE Latin1_General_CI_AI LIKE N'%Hugo Venturini%' AND m.status <> N'cancelled'
    AND NOT EXISTS (SELECT 1 FROM dbo.[meetings] x WHERE x.person_id = m.person_id AND x.suggested_contacts IS NOT NULL)
  ORDER BY CASE WHEN CAST(m.planned_at AS date) = '2026-10-01' THEN 0 ELSE 1 END, CASE WHEN m.planned_at <= SYSDATETIMEOFFSET() THEN 0 ELSE 1 END, m.planned_at DESC
)
UPDATE t SET suggested_contacts = N'Florian Fournier (Orazio) ; Alexandre Gerlic (Alan) ; Eleonore Crespeau (Pigment) ; Daphné Popin (Dust) ; Thomas Vuillemin (PM, Nabla) ; Emeric Planet (Senior Eng Mgr, Datadog) ; Thibault Roucou (Deezer).', updated_at = SYSDATETIMEOFFSET();
;WITH t AS (
  SELECT TOP 1 m.* FROM dbo.[meetings] m JOIN dbo.[people] p ON p.id = m.person_id
  WHERE p.name COLLATE Latin1_General_CI_AI LIKE N'%Philippe Magnat%' AND m.status <> N'cancelled'
    AND NOT EXISTS (SELECT 1 FROM dbo.[meetings] x WHERE x.person_id = m.person_id AND x.suggested_contacts IS NOT NULL)
  ORDER BY CASE WHEN m.planned_at <= SYSDATETIMEOFFSET() THEN 0 ELSE 1 END, m.planned_at DESC
)
UPDATE t SET suggested_contacts = N'Vincent Bottichio (ChapsVision) : oui, envoyer CV et lettre à Philippe ; Rachel Peylet ; Amélie Gavat et François Peylet (Danone) ; Michel Morel (moins sûr). Chez SAP : canal de recommandation interne.', updated_at = SYSDATETIMEOFFSET();
;WITH t AS (
  SELECT TOP 1 m.* FROM dbo.[meetings] m JOIN dbo.[people] p ON p.id = m.person_id
  WHERE p.name COLLATE Latin1_General_CI_AI LIKE N'%Rémi Chimot%' AND m.status <> N'cancelled'
    AND NOT EXISTS (SELECT 1 FROM dbo.[meetings] x WHERE x.person_id = m.person_id AND x.suggested_contacts IS NOT NULL)
  ORDER BY CASE WHEN CAST(m.planned_at AS date) = '2026-11-12' THEN 0 ELSE 1 END, CASE WHEN m.planned_at <= SYSDATETIMEOFFSET() THEN 0 ELSE 1 END, m.planned_at DESC
)
UPDATE t SET suggested_contacts = N'Screening rapide par le TAM Pennylane ; il me recommande dans le process et propose le poste Senior PM AI Studio Builder.', updated_at = SYSDATETIMEOFFSET();
;WITH t AS (
  SELECT TOP 1 m.* FROM dbo.[meetings] m JOIN dbo.[people] p ON p.id = m.person_id
  WHERE p.name COLLATE Latin1_General_CI_AI LIKE N'%Samuel Savin%' AND m.status <> N'cancelled'
    AND NOT EXISTS (SELECT 1 FROM dbo.[meetings] x WHERE x.person_id = m.person_id AND x.suggested_contacts IS NOT NULL)
  ORDER BY CASE WHEN m.planned_at <= SYSDATETIMEOFFSET() THEN 0 ELSE 1 END, m.planned_at DESC
)
UPDATE t SET suggested_contacts = N'Emeric Planet (Datadog) ; referral Datadog possible (CV, LinkedIn, e-mail).', updated_at = SYSDATETIMEOFFSET();
;WITH t AS (
  SELECT TOP 1 m.* FROM dbo.[meetings] m JOIN dbo.[people] p ON p.id = m.person_id
  WHERE p.name COLLATE Latin1_General_CI_AI LIKE N'%Quentin Sele%' AND m.status <> N'cancelled'
    AND NOT EXISTS (SELECT 1 FROM dbo.[meetings] x WHERE x.person_id = m.person_id AND x.suggested_contacts IS NOT NULL)
  ORDER BY CASE WHEN m.planned_at <= SYSDATETIMEOFFSET() THEN 0 ELSE 1 END, m.planned_at DESC
)
UPDATE t SET suggested_contacts = N'Talal (talent acquisition, Mistral).', updated_at = SYSDATETIMEOFFSET();
;WITH t AS (
  SELECT TOP 1 m.* FROM dbo.[meetings] m JOIN dbo.[people] p ON p.id = m.person_id
  WHERE p.name COLLATE Latin1_General_CI_AI LIKE N'%Alexandre Bilger%' AND m.status <> N'cancelled'
    AND NOT EXISTS (SELECT 1 FROM dbo.[meetings] x WHERE x.person_id = m.person_id AND x.suggested_contacts IS NOT NULL)
  ORDER BY CASE WHEN CAST(m.planned_at AS date) = '2026-07-01' THEN 0 ELSE 1 END, CASE WHEN m.planned_at <= SYSDATETIMEOFFSET() THEN 0 ELSE 1 END, m.planned_at DESC
)
UPDATE t SET suggested_contacts = N'L''équipe ChapsVision concernée, pour cadrer un des deux postes PM ; contacts alumni Télécom / X chez ChapsVision.', updated_at = SYSDATETIMEOFFSET();
;WITH t AS (
  SELECT TOP 1 m.* FROM dbo.[meetings] m JOIN dbo.[people] p ON p.id = m.person_id
  WHERE p.name COLLATE Latin1_General_CI_AI LIKE N'%Gregory Ponce%' AND m.status <> N'cancelled'
    AND NOT EXISTS (SELECT 1 FROM dbo.[meetings] x WHERE x.person_id = m.person_id AND x.suggested_contacts IS NOT NULL)
  ORDER BY CASE WHEN m.planned_at <= SYSDATETIMEOFFSET() THEN 0 ELSE 1 END, m.planned_at DESC
)
UPDATE t SET suggested_contacts = N'Gali Smith (sa manager chez Anaplan), pour le poste FCR qu''il quitte.', updated_at = SYSDATETIMEOFFSET();
;WITH t AS (
  SELECT TOP 1 m.* FROM dbo.[meetings] m JOIN dbo.[people] p ON p.id = m.person_id
  WHERE p.name COLLATE Latin1_General_CI_AI LIKE N'%Charles de Forge%' AND m.status <> N'cancelled'
    AND NOT EXISTS (SELECT 1 FROM dbo.[meetings] x WHERE x.person_id = m.person_id AND x.suggested_contacts IS NOT NULL)
  ORDER BY CASE WHEN m.planned_at <= SYSDATETIMEOFFSET() THEN 0 ELSE 1 END, m.planned_at DESC
)
UPDATE t SET suggested_contacts = N'Cités : Romain Chomet (fondateur d''allmates.ai) ; événement X-IA.', updated_at = SYSDATETIMEOFFSET();
GO

;WITH t AS (
  SELECT TOP 1 m.* FROM dbo.[meetings] m JOIN dbo.[people] p ON p.id = m.person_id
  WHERE p.name COLLATE Latin1_General_CI_AI LIKE N'%Guillaume Coffin%' AND m.status <> N'cancelled'
    AND NOT EXISTS (SELECT 1 FROM dbo.[meetings] x WHERE x.person_id = m.person_id AND x.source IS NOT NULL)
  ORDER BY CASE WHEN m.planned_at IS NULL THEN 1 ELSE 0 END, m.planned_at, m.created_at
)
UPDATE t SET source = N'via Sylvain Chambon', updated_at = SYSDATETIMEOFFSET();
;WITH t AS (
  SELECT TOP 1 m.* FROM dbo.[meetings] m JOIN dbo.[people] p ON p.id = m.person_id
  WHERE p.name COLLATE Latin1_General_CI_AI LIKE N'%Jean-David Niclet%' AND m.status <> N'cancelled'
    AND NOT EXISTS (SELECT 1 FROM dbo.[meetings] x WHERE x.person_id = m.person_id AND x.source IS NOT NULL)
  ORDER BY CASE WHEN m.planned_at IS NULL THEN 1 ELSE 0 END, m.planned_at, m.created_at
)
UPDATE t SET source = N'via Sylvain Chambon', updated_at = SYSDATETIMEOFFSET();
;WITH t AS (
  SELECT TOP 1 m.* FROM dbo.[meetings] m JOIN dbo.[people] p ON p.id = m.person_id
  WHERE p.name COLLATE Latin1_General_CI_AI LIKE N'%Antoine Collin%' AND m.status <> N'cancelled'
    AND NOT EXISTS (SELECT 1 FROM dbo.[meetings] x WHERE x.person_id = m.person_id AND x.source IS NOT NULL)
  ORDER BY CASE WHEN m.planned_at IS NULL THEN 1 ELSE 0 END, m.planned_at, m.created_at
)
UPDATE t SET source = N'via Sylvain Chambon', updated_at = SYSDATETIMEOFFSET();
;WITH t AS (
  SELECT TOP 1 m.* FROM dbo.[meetings] m JOIN dbo.[people] p ON p.id = m.person_id
  WHERE p.name COLLATE Latin1_General_CI_AI LIKE N'%Sophie Monnier%' AND m.status <> N'cancelled'
    AND NOT EXISTS (SELECT 1 FROM dbo.[meetings] x WHERE x.person_id = m.person_id AND x.source IS NOT NULL)
  ORDER BY CASE WHEN m.planned_at IS NULL THEN 1 ELSE 0 END, m.planned_at, m.created_at
)
UPDATE t SET source = N'via Sylvain Chambon', updated_at = SYSDATETIMEOFFSET();
;WITH t AS (
  SELECT TOP 1 m.* FROM dbo.[meetings] m JOIN dbo.[people] p ON p.id = m.person_id
  WHERE p.name COLLATE Latin1_General_CI_AI LIKE N'%Karim Méguin%' AND m.status <> N'cancelled'
    AND NOT EXISTS (SELECT 1 FROM dbo.[meetings] x WHERE x.person_id = m.person_id AND x.source IS NOT NULL)
  ORDER BY CASE WHEN m.planned_at IS NULL THEN 1 ELSE 0 END, m.planned_at, m.created_at
)
UPDATE t SET source = N'via Sylvain Chambon', updated_at = SYSDATETIMEOFFSET();
;WITH t AS (
  SELECT TOP 1 m.* FROM dbo.[meetings] m JOIN dbo.[people] p ON p.id = m.person_id
  WHERE p.name COLLATE Latin1_General_CI_AI LIKE N'%David Cortés%' AND m.status <> N'cancelled'
    AND NOT EXISTS (SELECT 1 FROM dbo.[meetings] x WHERE x.person_id = m.person_id AND x.source IS NOT NULL)
  ORDER BY CASE WHEN m.planned_at IS NULL THEN 1 ELSE 0 END, m.planned_at, m.created_at
)
UPDATE t SET source = N'via Sylvain Chambon', updated_at = SYSDATETIMEOFFSET();
;WITH t AS (
  SELECT TOP 1 m.* FROM dbo.[meetings] m JOIN dbo.[people] p ON p.id = m.person_id
  WHERE p.name COLLATE Latin1_General_CI_AI LIKE N'%François Sterrin%' AND m.status <> N'cancelled'
    AND NOT EXISTS (SELECT 1 FROM dbo.[meetings] x WHERE x.person_id = m.person_id AND x.source IS NOT NULL)
  ORDER BY CASE WHEN m.planned_at IS NULL THEN 1 ELSE 0 END, m.planned_at, m.created_at
)
UPDATE t SET source = N'via Sylvain Chambon', updated_at = SYSDATETIMEOFFSET();
;WITH t AS (
  SELECT TOP 1 m.* FROM dbo.[meetings] m JOIN dbo.[people] p ON p.id = m.person_id
  WHERE p.name COLLATE Latin1_General_CI_AI LIKE N'%Dominique Pfeiffer%' AND m.status <> N'cancelled'
    AND NOT EXISTS (SELECT 1 FROM dbo.[meetings] x WHERE x.person_id = m.person_id AND x.source IS NOT NULL)
  ORDER BY CASE WHEN m.planned_at IS NULL THEN 1 ELSE 0 END, m.planned_at, m.created_at
)
UPDATE t SET source = N'via Isabelle Tanchou', updated_at = SYSDATETIMEOFFSET();
;WITH t AS (
  SELECT TOP 1 m.* FROM dbo.[meetings] m JOIN dbo.[people] p ON p.id = m.person_id
  WHERE p.name COLLATE Latin1_General_CI_AI LIKE N'%Asvergas%' AND m.status <> N'cancelled'
    AND NOT EXISTS (SELECT 1 FROM dbo.[meetings] x WHERE x.person_id = m.person_id AND x.source IS NOT NULL)
  ORDER BY CASE WHEN m.planned_at IS NULL THEN 1 ELSE 0 END, m.planned_at, m.created_at
)
UPDATE t SET source = N'via Isabelle Tanchou', updated_at = SYSDATETIMEOFFSET();
;WITH t AS (
  SELECT TOP 1 m.* FROM dbo.[meetings] m JOIN dbo.[people] p ON p.id = m.person_id
  WHERE p.name COLLATE Latin1_General_CI_AI LIKE N'%Albert Meige%' AND m.status <> N'cancelled'
    AND NOT EXISTS (SELECT 1 FROM dbo.[meetings] x WHERE x.person_id = m.person_id AND x.source IS NOT NULL)
  ORDER BY CASE WHEN m.planned_at IS NULL THEN 1 ELSE 0 END, m.planned_at, m.created_at
)
UPDATE t SET source = N'via Grégoire de Belnay', updated_at = SYSDATETIMEOFFSET();
;WITH t AS (
  SELECT TOP 1 m.* FROM dbo.[meetings] m JOIN dbo.[people] p ON p.id = m.person_id
  WHERE p.name COLLATE Latin1_General_CI_AI LIKE N'%Christophe Salomon%' AND m.status <> N'cancelled'
    AND NOT EXISTS (SELECT 1 FROM dbo.[meetings] x WHERE x.person_id = m.person_id AND x.source IS NOT NULL)
  ORDER BY CASE WHEN m.planned_at IS NULL THEN 1 ELSE 0 END, m.planned_at, m.created_at
)
UPDATE t SET source = N'via Grégoire de Belnay', updated_at = SYSDATETIMEOFFSET();
;WITH t AS (
  SELECT TOP 1 m.* FROM dbo.[meetings] m JOIN dbo.[people] p ON p.id = m.person_id
  WHERE p.name COLLATE Latin1_General_CI_AI LIKE N'%Florent Maillarbeau%' AND m.status <> N'cancelled'
    AND NOT EXISTS (SELECT 1 FROM dbo.[meetings] x WHERE x.person_id = m.person_id AND x.source IS NOT NULL)
  ORDER BY CASE WHEN m.planned_at IS NULL THEN 1 ELSE 0 END, m.planned_at, m.created_at
)
UPDATE t SET source = N'via Grégoire de Belnay', updated_at = SYSDATETIMEOFFSET();
;WITH t AS (
  SELECT TOP 1 m.* FROM dbo.[meetings] m JOIN dbo.[people] p ON p.id = m.person_id
  WHERE p.name COLLATE Latin1_General_CI_AI LIKE N'%Antoine de Braquilanges%' AND m.status <> N'cancelled'
    AND NOT EXISTS (SELECT 1 FROM dbo.[meetings] x WHERE x.person_id = m.person_id AND x.source IS NOT NULL)
  ORDER BY CASE WHEN m.planned_at IS NULL THEN 1 ELSE 0 END, m.planned_at, m.created_at
)
UPDATE t SET source = N'via Grégoire de Belnay', updated_at = SYSDATETIMEOFFSET();
;WITH t AS (
  SELECT TOP 1 m.* FROM dbo.[meetings] m JOIN dbo.[people] p ON p.id = m.person_id
  WHERE p.name COLLATE Latin1_General_CI_AI LIKE N'%Florian Fournier%' AND m.status <> N'cancelled'
    AND NOT EXISTS (SELECT 1 FROM dbo.[meetings] x WHERE x.person_id = m.person_id AND x.source IS NOT NULL)
  ORDER BY CASE WHEN m.planned_at IS NULL THEN 1 ELSE 0 END, m.planned_at, m.created_at
)
UPDATE t SET source = N'via Hugo Venturini', updated_at = SYSDATETIMEOFFSET();
;WITH t AS (
  SELECT TOP 1 m.* FROM dbo.[meetings] m JOIN dbo.[people] p ON p.id = m.person_id
  WHERE p.name COLLATE Latin1_General_CI_AI LIKE N'%Alexandre Gerlic%' AND m.status <> N'cancelled'
    AND NOT EXISTS (SELECT 1 FROM dbo.[meetings] x WHERE x.person_id = m.person_id AND x.source IS NOT NULL)
  ORDER BY CASE WHEN m.planned_at IS NULL THEN 1 ELSE 0 END, m.planned_at, m.created_at
)
UPDATE t SET source = N'via Hugo Venturini', updated_at = SYSDATETIMEOFFSET();
;WITH t AS (
  SELECT TOP 1 m.* FROM dbo.[meetings] m JOIN dbo.[people] p ON p.id = m.person_id
  WHERE p.name COLLATE Latin1_General_CI_AI LIKE N'%Eleonore Crespeau%' AND m.status <> N'cancelled'
    AND NOT EXISTS (SELECT 1 FROM dbo.[meetings] x WHERE x.person_id = m.person_id AND x.source IS NOT NULL)
  ORDER BY CASE WHEN m.planned_at IS NULL THEN 1 ELSE 0 END, m.planned_at, m.created_at
)
UPDATE t SET source = N'via Hugo Venturini', updated_at = SYSDATETIMEOFFSET();
;WITH t AS (
  SELECT TOP 1 m.* FROM dbo.[meetings] m JOIN dbo.[people] p ON p.id = m.person_id
  WHERE p.name COLLATE Latin1_General_CI_AI LIKE N'%Daphné Popin%' AND m.status <> N'cancelled'
    AND NOT EXISTS (SELECT 1 FROM dbo.[meetings] x WHERE x.person_id = m.person_id AND x.source IS NOT NULL)
  ORDER BY CASE WHEN m.planned_at IS NULL THEN 1 ELSE 0 END, m.planned_at, m.created_at
)
UPDATE t SET source = N'via Hugo Venturini', updated_at = SYSDATETIMEOFFSET();
;WITH t AS (
  SELECT TOP 1 m.* FROM dbo.[meetings] m JOIN dbo.[people] p ON p.id = m.person_id
  WHERE p.name COLLATE Latin1_General_CI_AI LIKE N'%Thomas Vuillemin%' AND m.status <> N'cancelled'
    AND NOT EXISTS (SELECT 1 FROM dbo.[meetings] x WHERE x.person_id = m.person_id AND x.source IS NOT NULL)
  ORDER BY CASE WHEN m.planned_at IS NULL THEN 1 ELSE 0 END, m.planned_at, m.created_at
)
UPDATE t SET source = N'via Hugo Venturini', updated_at = SYSDATETIMEOFFSET();
;WITH t AS (
  SELECT TOP 1 m.* FROM dbo.[meetings] m JOIN dbo.[people] p ON p.id = m.person_id
  WHERE p.name COLLATE Latin1_General_CI_AI LIKE N'%Emeric Planet%' AND m.status <> N'cancelled'
    AND NOT EXISTS (SELECT 1 FROM dbo.[meetings] x WHERE x.person_id = m.person_id AND x.source IS NOT NULL)
  ORDER BY CASE WHEN m.planned_at IS NULL THEN 1 ELSE 0 END, m.planned_at, m.created_at
)
UPDATE t SET source = N'via Hugo Venturini', updated_at = SYSDATETIMEOFFSET();
;WITH t AS (
  SELECT TOP 1 m.* FROM dbo.[meetings] m JOIN dbo.[people] p ON p.id = m.person_id
  WHERE p.name COLLATE Latin1_General_CI_AI LIKE N'%Thibault Roucou%' AND m.status <> N'cancelled'
    AND NOT EXISTS (SELECT 1 FROM dbo.[meetings] x WHERE x.person_id = m.person_id AND x.source IS NOT NULL)
  ORDER BY CASE WHEN m.planned_at IS NULL THEN 1 ELSE 0 END, m.planned_at, m.created_at
)
UPDATE t SET source = N'via Hugo Venturini', updated_at = SYSDATETIMEOFFSET();
;WITH t AS (
  SELECT TOP 1 m.* FROM dbo.[meetings] m JOIN dbo.[people] p ON p.id = m.person_id
  WHERE p.name COLLATE Latin1_General_CI_AI LIKE N'%Vincent Bottichio%' AND m.status <> N'cancelled'
    AND NOT EXISTS (SELECT 1 FROM dbo.[meetings] x WHERE x.person_id = m.person_id AND x.source IS NOT NULL)
  ORDER BY CASE WHEN m.planned_at IS NULL THEN 1 ELSE 0 END, m.planned_at, m.created_at
)
UPDATE t SET source = N'via Philippe Magnat', updated_at = SYSDATETIMEOFFSET();
;WITH t AS (
  SELECT TOP 1 m.* FROM dbo.[meetings] m JOIN dbo.[people] p ON p.id = m.person_id
  WHERE p.name COLLATE Latin1_General_CI_AI LIKE N'%Rachel Peylet%' AND m.status <> N'cancelled'
    AND NOT EXISTS (SELECT 1 FROM dbo.[meetings] x WHERE x.person_id = m.person_id AND x.source IS NOT NULL)
  ORDER BY CASE WHEN m.planned_at IS NULL THEN 1 ELSE 0 END, m.planned_at, m.created_at
)
UPDATE t SET source = N'via Philippe Magnat', updated_at = SYSDATETIMEOFFSET();
;WITH t AS (
  SELECT TOP 1 m.* FROM dbo.[meetings] m JOIN dbo.[people] p ON p.id = m.person_id
  WHERE p.name COLLATE Latin1_General_CI_AI LIKE N'%Amélie Gavat%' AND m.status <> N'cancelled'
    AND NOT EXISTS (SELECT 1 FROM dbo.[meetings] x WHERE x.person_id = m.person_id AND x.source IS NOT NULL)
  ORDER BY CASE WHEN m.planned_at IS NULL THEN 1 ELSE 0 END, m.planned_at, m.created_at
)
UPDATE t SET source = N'via Philippe Magnat', updated_at = SYSDATETIMEOFFSET();
;WITH t AS (
  SELECT TOP 1 m.* FROM dbo.[meetings] m JOIN dbo.[people] p ON p.id = m.person_id
  WHERE p.name COLLATE Latin1_General_CI_AI LIKE N'%François Peylet%' AND m.status <> N'cancelled'
    AND NOT EXISTS (SELECT 1 FROM dbo.[meetings] x WHERE x.person_id = m.person_id AND x.source IS NOT NULL)
  ORDER BY CASE WHEN m.planned_at IS NULL THEN 1 ELSE 0 END, m.planned_at, m.created_at
)
UPDATE t SET source = N'via Philippe Magnat', updated_at = SYSDATETIMEOFFSET();
;WITH t AS (
  SELECT TOP 1 m.* FROM dbo.[meetings] m JOIN dbo.[people] p ON p.id = m.person_id
  WHERE p.name COLLATE Latin1_General_CI_AI LIKE N'%Michel Morel%' AND m.status <> N'cancelled'
    AND NOT EXISTS (SELECT 1 FROM dbo.[meetings] x WHERE x.person_id = m.person_id AND x.source IS NOT NULL)
  ORDER BY CASE WHEN m.planned_at IS NULL THEN 1 ELSE 0 END, m.planned_at, m.created_at
)
UPDATE t SET source = N'via Philippe Magnat', updated_at = SYSDATETIMEOFFSET();
GO

