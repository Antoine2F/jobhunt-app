// Rencontres réseau : recherche, tri et enchaînement (qui m'a mené à qui).
// Utilisé par le site et par l'API : ce fichier ne dépend que des types du schéma.
import type { Introduction, Meeting, Person } from "./schema.js";

type MeetingLike = Pick<Meeting, "id" | "person_id" | "status" | "planned_at" | "created_at"> &
  Partial<Pick<Meeting, "source" | "source_meeting_id" | "topic" | "outcome" | "next_actions" | "suggested_contacts">>;
type PersonLike = Pick<Person, "id" | "name"> & Partial<Pick<Person, "company_name" | "role">>;
type IntroLike = Pick<Introduction, "introducer_id" | "introduced_id">;

/** Minuscules, sans accents ni ponctuation : pour comparer des noms saisis à la main. */
export function normText(s: string | null | undefined): string {
  return (s ?? "")
    .normalize("NFD")
    .replace(/[̀-ͯ]/g, "")
    .toLowerCase()
    .replace(/[^a-z0-9]+/g, " ")
    .trim();
}

/** Recherche dans le nom du contact et dans les infos de la rencontre ; tous les mots doivent y être. */
export function meetingMatches(m: MeetingLike, person: PersonLike | undefined | null, query: string): boolean {
  const words = normText(query).split(" ").filter(Boolean);
  if (!words.length) return true;
  const hay = normText(
    [person?.name, person?.company_name, person?.role, m.topic, m.source, m.outcome, m.next_actions, m.suggested_contacts].join(" "),
  );
  return words.every((w) => hay.includes(w));
}

/** Plus récente d'abord ; les rencontres sans date (à voir) en tête. */
export function byMeetingDateDesc(a: MeetingLike, b: MeetingLike): number {
  if (!a.planned_at && !b.planned_at) return b.created_at.localeCompare(a.created_at);
  if (!a.planned_at) return -1;
  if (!b.planned_at) return 1;
  return b.planned_at.localeCompare(a.planned_at);
}

/** Une rencontre « planifiée » dont la date est passée : elle a sans doute eu lieu. */
export function isOverduePlanned(m: MeetingLike, now = new Date()): boolean {
  return m.status === "planned" && !!m.planned_at && Date.parse(m.planned_at) < now.getTime();
}

const time = (m: MeetingLike) => (m.planned_at ? Date.parse(m.planned_at) : Number.POSITIVE_INFINITY);
const chrono = (a: MeetingLike, b: MeetingLike) => time(a) - time(b) || a.created_at.localeCompare(b.created_at);

/**
 * La rencontre dont celle-ci découle :
 * 1. celle indiquée explicitement (source_meeting_id) ;
 * 2. sinon, si ce n'est pas la première rencontre avec cette personne, la précédente avec elle ;
 * 3. sinon, la dernière rencontre (avant celle-ci) avec la personne qui me l'a présentée :
 *    introduction enregistrée, ou nom cité dans la source (« via Sylvain Chambon »).
 */
export function meetingParent<M extends MeetingLike>(m: M, meetings: M[], people: PersonLike[], intros: IntroLike[] = []): M | null {
  if (m.source_meeting_id) return meetings.find((x) => x.id === m.source_meeting_id && x.id !== m.id) ?? null;

  const live = meetings.filter((x) => x.status !== "cancelled" && x.id !== m.id);
  const before = (x: M) => chrono(x, m) < 0;

  const samePerson = live.filter((x) => x.person_id === m.person_id && before(x)).sort(chrono);
  if (samePerson.length) return samePerson[samePerson.length - 1];

  const introducers = new Set(intros.filter((i) => i.introduced_id === m.person_id).map((i) => i.introducer_id));
  const source = ` ${normText(m.source)} `;
  if (source.trim()) {
    for (const p of people) {
      const n = normText(p.name);
      // Un nom complet (prénom + nom), pour ne pas confondre deux « Antoine ».
      if (p.id !== m.person_id && n.includes(" ") && source.includes(` ${n} `)) introducers.add(p.id);
    }
  }
  const candidates = live.filter((x) => introducers.has(x.person_id) && before(x)).sort(chrono);
  return candidates.length ? candidates[candidates.length - 1] : null;
}

export interface FollowUpNode<M> {
  meeting: M;
  children: FollowUpNode<M>[];
}

/** Les rencontres qui ont eu lieu ou sont prévues suite à `rootId`, en arbre, dans l'ordre chronologique. */
export function followUps<M extends MeetingLike>(rootId: string, meetings: M[], people: PersonLike[], intros: IntroLike[] = []): FollowUpNode<M>[] {
  const childrenOf = new Map<string, M[]>();
  for (const m of meetings) {
    if (m.status === "cancelled") continue;
    const parent = meetingParent(m, meetings, people, intros);
    if (!parent) continue;
    childrenOf.set(parent.id, [...(childrenOf.get(parent.id) ?? []), m]);
  }
  const seen = new Set<string>([rootId]);
  const build = (id: string): FollowUpNode<M>[] =>
    (childrenOf.get(id) ?? [])
      .sort(chrono)
      .filter((c) => !seen.has(c.id) && seen.add(c.id))
      .map((c) => ({ meeting: c, children: build(c.id) }));
  return build(rootId);
}
