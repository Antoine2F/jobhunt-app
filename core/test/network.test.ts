import { describe, expect, it } from "vitest";
import { byMeetingDateDesc, followUps, isOverduePlanned, meetingMatches, meetingParent, schemaBatches } from "../src/index.js";

const base = { created_at: "2026-01-01T00:00:00Z" };
const people = [
  { id: "sylvain", name: "Sylvain Chambon", company_name: "SLB" },
  { id: "coffin", name: "Guillaume Coffin", company_name: "Agvise" },
  { id: "niclet", name: "Jean-David Niclet" },
  { id: "isa", name: "Isabelle Tanchou" },
  { id: "dom", name: "Dominique Pfeiffer" },
];
type M = Parameters<typeof meetingMatches>[0];
const meetings: M[] = [
  { ...base, id: "m-syl", person_id: "sylvain", status: "seen", planned_at: "2026-11-20T10:00:00Z", topic: "Café", suggested_contacts: "Guillaume Coffin (X95)" },
  { ...base, id: "m-cof", person_id: "coffin", status: "seen", planned_at: "2026-11-25T10:00:00Z", source: "via Sylvain Chambon" },
  { ...base, id: "m-cof2", person_id: "coffin", status: "planned", planned_at: "2026-12-10T10:00:00Z" },
  { ...base, id: "m-nic", person_id: "niclet", status: "to_see", planned_at: null, source: "Via Sylvain CHAMBON (X97)" },
  { ...base, id: "m-isa", person_id: "isa", status: "seen", planned_at: "2026-11-12T13:30:00Z" },
  { ...base, id: "m-dom", person_id: "dom", status: "planned", planned_at: "2026-12-05T09:00:00Z" },
];
const intros = [{ introducer_id: "isa", introduced_id: "dom" }];

describe("rencontres réseau", () => {
  it("recherche dans le nom du contact et les infos de la rencontre, sans accents", () => {
    expect(meetingMatches(meetings[0], people[0], "chambon cafe")).toBe(true);
    expect(meetingMatches(meetings[0], people[0], "coffin")).toBe(true);
    expect(meetingMatches(meetings[0], people[0], "pfeiffer")).toBe(false);
  });

  it("trie la plus récente d'abord, les rencontres sans date en tête", () => {
    expect([...meetings].sort(byMeetingDateDesc).map((m) => m.id)).toEqual(["m-nic", "m-cof2", "m-dom", "m-cof", "m-syl", "m-isa"]);
  });

  it("repère les rencontres planifiées dans le passé", () => {
    const now = new Date("2026-12-07T00:00:00Z");
    expect(isOverduePlanned(meetings[5], now)).toBe(true);
    expect(isOverduePlanned(meetings[2], now)).toBe(false);
    expect(isOverduePlanned(meetings[1], now)).toBe(false);
  });

  it("déduit la rencontre d'origine : source, introduction, rencontre précédente", () => {
    expect(meetingParent(meetings[1], meetings, people, intros)?.id).toBe("m-syl");
    expect(meetingParent(meetings[2], meetings, people, intros)?.id).toBe("m-cof");
    expect(meetingParent(meetings[3], meetings, people, intros)?.id).toBe("m-syl");
    expect(meetingParent(meetings[5], meetings, people, intros)?.id).toBe("m-isa");
    expect(meetingParent(meetings[0], meetings, people, intros)).toBeNull();
    expect(meetingParent({ ...meetings[5], source_meeting_id: "m-syl" }, meetings, people, intros)?.id).toBe("m-syl");
  });

  it("construit l'arbre des rencontres suivantes", () => {
    const tree = followUps("m-syl", meetings, people, intros);
    expect(tree.map((n) => n.meeting.id)).toEqual(["m-cof", "m-nic"]);
    expect(tree[0].children.map((n) => n.meeting.id)).toEqual(["m-cof2"]);
    expect(followUps("m-isa", meetings, people, intros).map((n) => n.meeting.id)).toEqual(["m-dom"]);
  });

  it("ne boucle pas sur des liens circulaires", () => {
    const loop: M[] = [
      { ...meetings[0], source_meeting_id: "m-cof" },
      { ...meetings[1], source_meeting_id: "m-syl" },
    ];
    expect(followUps("m-syl", loop, people).map((n) => n.meeting.id)).toEqual(["m-cof"]);
  });

  it("nettoie le réseau en SQL : Chabert, LHH, doublon Crevoisier, infos Notion", () => {
    const sql = schemaBatches().join("\n");
    expect(sql).toContain("LIKE N'%chabert%'");
    expect(sql).toContain("LIKE N'%LHH%'");
    expect(sql).toContain("N'Guillaume de Crev'");
    expect(sql).toContain("suggested_contacts = N'Guillaume Coffin");
    expect(sql).toContain("source = N'via Sylvain Chambon'");
    expect(sql).not.toMatch(/^GO$/m);
  });
});
