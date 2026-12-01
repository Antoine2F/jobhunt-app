// Corrections ponctuelles des données du réseau, jouées après le schéma (voir sql-schema.ts).
// Toutes idempotentes : rejouées à chaque démarrage, elles ne changent plus rien une fois appliquées.
// Les noms sont comparés sans tenir compte des accents ni de la casse.

const CI_AI = "COLLATE Latin1_General_CI_AI";
const q = (s: string) => `N'${s.replace(/'/g, "''")}'`;
const nameLike = (col: string, name: string) => `${col} ${CI_AI} LIKE ${q(`%${name}%`)}`;

/** Chabert et LHH (accompagnement personnel, pas du réseau) : personnes, leurs rencontres et introductions. */
const PURGE_FILTER = `(${nameLike("name", "chabert")} OR ${nameLike("name", "LHH")} OR ${nameLike("company_name", "LHH")} OR ${nameLike("tags", "LHH")})`;
const PURGE = `DELETE FROM dbo.[introductions]
  WHERE introducer_id IN (SELECT id FROM dbo.[people] WHERE ${PURGE_FILTER})
     OR introduced_id IN (SELECT id FROM dbo.[people] WHERE ${PURGE_FILTER});
DELETE FROM dbo.[meetings]
  WHERE person_id IN (SELECT id FROM dbo.[people] WHERE ${PURGE_FILTER})
     OR ${nameLike("topic", "chabert")} OR ${nameLike("topic", "LHH")};
DELETE FROM dbo.[people] WHERE ${PURGE_FILTER};
`;

/**
 * « Guillaume de Crev » et « Guillaume de Crevoisier » sont la même personne : on garde la fiche
 * « Crevoisier » la plus ancienne, on la complète avec les autres, on y rattache leurs rencontres
 * et introductions, puis on supprime les doublons.
 */
const MERGE_CREVOISIER = `DECLARE @dst NVARCHAR(36) = (SELECT TOP 1 id FROM dbo.[people] WHERE ${nameLike("name", "Guillaume de Crevoisier")} ORDER BY created_at);
DECLARE @src NVARCHAR(36);
WHILE 1 = 1
BEGIN
  SET @src = (SELECT TOP 1 id FROM dbo.[people]
    WHERE id <> ISNULL(@dst, N'')
      AND (RTRIM(name) ${CI_AI} = N'Guillaume de Crev' OR RTRIM(name) ${CI_AI} LIKE N'Guillaume de Crev[ .(,]%' OR ${nameLike("name", "Guillaume de Crevoisier")})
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
`;

/**
 * Notes Notion « Recherche Boulot / Réseau » : qui chaque personne m'a proposé de rencontrer.
 * Écrit sur sa rencontre passée (celle du jour indiqué si on le connaît), seulement si aucune
 * de ses rencontres n'a encore cette information.
 */
const SUGGESTED: { person: string; date?: string; text: string }[] = [
  {
    person: "Isabelle Tanchou",
    date: "2026-11-12",
    text: "Dominique Pfeiffer (X95, Google) ; JC Asvergas (président du groupe X IT Digital, orthographe à vérifier). Groupes : OSE78, AVARAP, ACT, X IT Digital.",
  },
  {
    person: "Grégoire de Belnay",
    text: "Albert Meige (Arthur D. Little, Blue Shift) en priorité ; Christophe Salomon (X94, COMEX Thales) ; Florent Maillarbeau (Comand AI) ; plus tard Antoine de Braquilanges (Helsing Paris).",
  },
  {
    person: "Sylvain Chambon",
    text: "Guillaume Coffin (X95, Agvise) en premier, de sa part ; Jean-David Niclet (X97, VC) ; Antoine Collin (PM, Accenture) ; Sophie Monnier et Karim Méguin (X97) du groupe XIA ; David Cortés (AI Evidence) ; François Sterrin (X97, Datacat).",
  },
  {
    person: "Hugo Venturini",
    date: "2026-10-01",
    text: "Florian Fournier (Orazio) ; Alexandre Gerlic (Alan) ; Eleonore Crespeau (Pigment) ; Daphné Popin (Dust) ; Thomas Vuillemin (PM, Nabla) ; Emeric Planet (Senior Eng Mgr, Datadog) ; Thibault Roucou (Deezer).",
  },
  {
    person: "Philippe Magnat",
    text: "Vincent Bottichio (ChapsVision) : oui, envoyer CV et lettre à Philippe ; Rachel Peylet ; Amélie Gavat et François Peylet (Danone) ; Michel Morel (moins sûr). Chez SAP : canal de recommandation interne.",
  },
  {
    person: "Rémi Chimot",
    date: "2026-11-12",
    text: "Screening rapide par le TAM Pennylane ; il me recommande dans le process et propose le poste Senior PM AI Studio Builder.",
  },
  {
    person: "Samuel Savin",
    text: "Emeric Planet (Datadog) ; referral Datadog possible (CV, LinkedIn, e-mail).",
  },
  { person: "Quentin Sele", text: "Talal (talent acquisition, Mistral)." },
  {
    person: "Alexandre Bilger",
    date: "2026-07-01",
    text: "L'équipe ChapsVision concernée, pour cadrer un des deux postes PM ; contacts alumni Télécom / X chez ChapsVision.",
  },
  { person: "Gregory Ponce", text: "Gali Smith (sa manager chez Anaplan), pour le poste FCR qu'il quitte." },
  { person: "Charles de Forge", text: "Cités : Romain Chomet (fondateur d'allmates.ai) ; événement X-IA." },
];

/** Qui m'a présenté qui, d'après les mêmes notes : renseigne la source de la première rencontre. */
const VIA: Record<string, string[]> = {
  "Sylvain Chambon": ["Guillaume Coffin", "Jean-David Niclet", "Antoine Collin", "Sophie Monnier", "Karim Méguin", "David Cortés", "François Sterrin"],
  "Isabelle Tanchou": ["Dominique Pfeiffer", "Asvergas"],
  "Grégoire de Belnay": ["Albert Meige", "Christophe Salomon", "Florent Maillarbeau", "Antoine de Braquilanges"],
  "Hugo Venturini": ["Florian Fournier", "Alexandre Gerlic", "Eleonore Crespeau", "Daphné Popin", "Thomas Vuillemin", "Emeric Planet", "Thibault Roucou"],
  "Philippe Magnat": ["Vincent Bottichio", "Rachel Peylet", "Amélie Gavat", "François Peylet", "Michel Morel"],
};

const suggested = ({ person, date, text }: (typeof SUGGESTED)[number]) => `;WITH t AS (
  SELECT TOP 1 m.* FROM dbo.[meetings] m JOIN dbo.[people] p ON p.id = m.person_id
  WHERE ${nameLike("p.name", person)} AND m.status <> N'cancelled'
    AND NOT EXISTS (SELECT 1 FROM dbo.[meetings] x WHERE x.person_id = m.person_id AND x.suggested_contacts IS NOT NULL)
  ORDER BY ${date ? `CASE WHEN CAST(m.planned_at AS date) = '${date}' THEN 0 ELSE 1 END, ` : ""}CASE WHEN m.planned_at <= SYSDATETIMEOFFSET() THEN 0 ELSE 1 END, m.planned_at DESC
)
UPDATE t SET suggested_contacts = ${q(text)}, updated_at = SYSDATETIMEOFFSET();
`;

const via = (introducer: string, person: string) => `;WITH t AS (
  SELECT TOP 1 m.* FROM dbo.[meetings] m JOIN dbo.[people] p ON p.id = m.person_id
  WHERE ${nameLike("p.name", person)} AND m.status <> N'cancelled'
    AND NOT EXISTS (SELECT 1 FROM dbo.[meetings] x WHERE x.person_id = m.person_id AND x.source IS NOT NULL)
  ORDER BY CASE WHEN m.planned_at IS NULL THEN 1 ELSE 0 END, m.planned_at, m.created_at
)
UPDATE t SET source = ${q(`via ${introducer}`)}, updated_at = SYSDATETIMEOFFSET();
`;

export const NETWORK_DATA_UPDATES = [
  PURGE,
  MERGE_CREVOISIER,
  SUGGESTED.map(suggested).join(""),
  Object.entries(VIA)
    .flatMap(([introducer, people]) => people.map((p) => via(introducer, p)))
    .join(""),
];
