import { useEffect, useState } from "react";
import { Link, useLocation, useNavigate, useParams } from "react-router-dom";
import type { Introduction, Meeting, Person } from "@jobhunt/core";
import { byMeetingDateDesc, followUps, meetingParent, type FollowUpNode } from "@jobhunt/core/network";
import { api, useApi } from "../api";
import { fmtDate, fromLocalInput, MEETING_STATUS, STRENGTH, toLocalInput } from "../labels";
import { formData, Loading, Select, useToast } from "../ui";
import { meetingTitle, PersonFields } from "./Network";

export function PersonPage() {
  const { id } = useParams();
  const person = useApi<Person>(`/people/${id}`);
  const meetings = useApi<Meeting[]>("/meetings");
  const people = useApi<Person[]>("/people");
  const intros = useApi<Introduction[]>("/introductions");
  const { hash } = useLocation();
  const [editing, setEditing] = useState(false);
  const [adding, setAdding] = useState(false);
  const toast = useToast();
  const navigate = useNavigate();
  const p = person.data;
  const ready = Boolean(p && meetings.data && people.data && intros.data);
  // Arrivée depuis la liste des rencontres (#id) : on fait défiler jusqu'à la rencontre.
  useEffect(() => {
    if (ready && hash) document.getElementById(hash.slice(1))?.scrollIntoView({ block: "start" });
  }, [ready, hash]);
  if (!p || !meetings.data || !people.data || !intros.data) return <Loading error={person.error} loading />;
  const mine = meetings.data.filter((m) => m.person_id === p.id).sort(byMeetingDateDesc);
  const others = [...meetings.data].sort(byMeetingDateDesc);
  const peopleById = new Map(people.data.map((x) => [x.id, x]));

  async function saveMeeting(e: React.FormEvent<HTMLFormElement>, mId?: string) {
    const f = formData(e);
    const body = { ...f, person_id: p!.id, planned_at: fromLocalInput(f.planned_at ?? "") };
    // Les champs vides effacent la valeur (formData les met à null).
    if (mId) await api(`/meetings/${mId}`, { method: "PATCH", body });
    else await api("/meetings", { method: "POST", body });
    toast("Rencontre enregistrée");
    setAdding(false);
    meetings.reload();
  }

  return (
    <>
      <p className="small">
        <Link to="/reseau">← Réseau</Link>
      </p>
      {editing ? (
        <form
          className="card form"
          onSubmit={async (e) => {
            await api(`/people/${p.id}`, { method: "PATCH", body: formData(e) });
            setEditing(false);
            person.reload();
          }}
        >
          <PersonFields p={p} />
          <div className="row full">
            <button className="primary">Enregistrer</button>
            <button type="button" onClick={() => setEditing(false)}>Annuler</button>
            <button
              type="button"
              className="danger"
              style={{ marginLeft: "auto" }}
              onClick={async () => {
                if (!confirm(`Supprimer ${p.name} et ses rencontres ?`)) return;
                await api(`/people/${p.id}`, { method: "DELETE" });
                navigate("/reseau");
              }}
            >
              Supprimer
            </button>
          </div>
        </form>
      ) : (
        <>
          <div className="spread">
            <div>
              <h1 style={{ marginBottom: 4 }}>{p.name}</h1>
              <div className="muted">{[p.role, p.company_name].filter(Boolean).join(" · ")}</div>
            </div>
            <button onClick={() => setEditing(true)}>Modifier</button>
          </div>
          <dl className="props card" style={{ marginTop: 12 }}>
            {p.strength && (<><dt>Lien</dt><dd>{STRENGTH[String(p.strength)]}</dd></>)}
            {p.past_companies && (<><dt>Parcours</dt><dd>{p.past_companies}</dd></>)}
            {p.tags && (<><dt>Tags</dt><dd>{p.tags}</dd></>)}
            {p.email && (<><dt>E-mail</dt><dd><a href={`mailto:${p.email}`}>{p.email}</a></dd></>)}
            {p.linkedin_url && (<><dt>LinkedIn</dt><dd><a href={p.linkedin_url} target="_blank" rel="noreferrer noopener">Profil ↗</a></dd></>)}
            {p.notes && (<><dt>Notes</dt><dd style={{ whiteSpace: "pre-wrap" }}>{p.notes}</dd></>)}
          </dl>
        </>
      )}

      <div className="spread" style={{ alignItems: "center" }}>
        <h2>Rencontres</h2>
        {!adding && <button onClick={() => setAdding(true)}>+ Rencontre</button>}
      </div>
      {adding && <MeetingForm others={others} people={peopleById} onSubmit={(e) => saveMeeting(e)} onCancel={() => setAdding(false)} />}
      {mine.length === 0 && !adding && <p className="empty">Aucune rencontre.</p>}
      <div className="stack">
        {mine.map((m) => {
          const parent = meetingParent(m, meetings.data!, people.data!, intros.data!);
          const tree = followUps(m.id, meetings.data!, people.data!, intros.data!);
          return (
            <details key={m.id} id={m.id} className="card" open={hash === `#${m.id}` || (m.status !== "seen" && m.status !== "cancelled")}>
              <summary className="row" style={{ cursor: "pointer" }}>
                <span className="chip">{MEETING_STATUS[m.status]}</span>
                <b>{meetingTitle(m)}</b>
                <span className="muted small">{fmtDate(m.planned_at, true)}</span>
                {m.offer_id && <Link to={`/offres/${m.offer_id}`} className="small">offre liée</Link>}
                {m.notion_url && (
                  <a href={m.notion_url} target="_blank" rel="noreferrer noopener" className="small" onClick={(e) => e.stopPropagation()}>
                    Débrief Notion ↗
                  </a>
                )}
              </summary>
              {parent && (
                <p className="small muted" style={{ margin: "8px 0 0" }}>
                  Suite à : <MeetingLink m={parent} person={peopleById.get(parent.person_id)} />
                </p>
              )}
              {m.suggested_contacts && (
                <p className="small" style={{ margin: "8px 0 0" }}>
                  <b>Propose de rencontrer :</b> {m.suggested_contacts}
                </p>
              )}
              <FollowUps root={m} person={p} tree={tree} people={peopleById} />
              <div style={{ marginTop: 10 }}>
                <MeetingForm m={m} others={others} people={peopleById} onSubmit={(e) => saveMeeting(e, m.id)} />
              </div>
            </details>
          );
        })}
      </div>
    </>
  );
}

function MeetingLink({ m, person }: { m: Meeting; person?: Person }) {
  return (
    <Link to={`/reseau/${m.person_id}#${m.id}`}>
      {person?.name ?? "?"}
      {m.planned_at && ` (${fmtDate(m.planned_at)})`}
    </Link>
  );
}

/** Diagramme : les rencontres qui ont eu lieu ou sont prévues suite à celle-ci, et leurs propres suites. */
function FollowUps({ root, person, tree, people }: { root: Meeting; person: Person; tree: FollowUpNode<Meeting>[]; people: Map<string, Person> }) {
  const now = Date.now();
  const count = (nodes: FollowUpNode<Meeting>[]): number => nodes.reduce((n, x) => n + 1 + count(x.children), 0);
  const node = (m: Meeting, p: Person | undefined, root = false) => {
    const future = !m.planned_at || Date.parse(m.planned_at) >= now;
    return (
      <span className={`tree-node${root ? " root" : ""}${future ? " future" : ""}`}>
        {root ? <span>{p?.name ?? "?"}</span> : <Link to={`/reseau/${m.person_id}#${m.id}`}>{p?.name ?? "?"}</Link>}
        {p?.company_name && <span className="muted">{p.company_name}</span>}
        <span className="chip small">{MEETING_STATUS[m.status]}</span>
        {m.planned_at && <span className="muted">{fmtDate(m.planned_at)}</span>}
      </span>
    );
  };
  const branch = (nodes: FollowUpNode<Meeting>[]) => (
    <ul>
      {nodes.map((n) => (
        <li key={n.meeting.id}>
          {node(n.meeting, people.get(n.meeting.person_id))}
          {n.children.length > 0 && branch(n.children)}
        </li>
      ))}
    </ul>
  );
  return (
    <div className="followups">
      <h4>Rencontres suivantes ({count(tree)})</h4>
      {tree.length === 0 ? (
        <p className="small muted" style={{ margin: 0 }}>
          Aucune pour l'instant. Une rencontre se rattache à celle-ci par sa source (« via {person.name} »), une introduction, ou le champ « Suite à ».
        </p>
      ) : (
        <ul className="tree">
          <li>
            {node(root, person, true)}
            {branch(tree)}
          </li>
        </ul>
      )}
    </div>
  );
}

function MeetingForm({
  m,
  others,
  people,
  onSubmit,
  onCancel,
}: {
  m?: Meeting;
  others: Meeting[];
  people: Map<string, Person>;
  onSubmit: (e: React.FormEvent<HTMLFormElement>) => void;
  onCancel?: () => void;
}) {
  const parents = Object.fromEntries([
    ["", "— déduite de la source —"],
    ...others
      .filter((x) => x.id !== m?.id && x.status !== "cancelled")
      .map((x) => [x.id, `${people.get(x.person_id)?.name ?? "?"}${x.planned_at ? ` · ${fmtDate(x.planned_at)}` : ""}${x.topic ? ` · ${x.topic}` : ""}`]),
  ]);
  return (
    <form className="form" onSubmit={onSubmit} style={{ marginBottom: 10 }}>
      <Select name="status" label="Statut" options={MEETING_STATUS} defaultValue={m?.status ?? "to_see"} />
      <label>
        Date
        <input name="planned_at" type="datetime-local" defaultValue={toLocalInput(m?.planned_at)} />
      </label>
      <label className="full">
        Sujet
        <input name="topic" defaultValue={m?.topic ?? ""} />
      </label>
      <label>
        Source (qui me l'a présenté, d'où vient le contact)
        <input name="source" placeholder="via Prénom Nom, AX Carrière, LinkedIn…" defaultValue={m?.source ?? ""} />
      </label>
      <Select name="source_meeting_id" label="Suite à la rencontre" options={parents} defaultValue={m?.source_meeting_id ?? ""} />
      <label className="full">
        Page de débrief Notion
        <input name="notion_url" type="url" placeholder="https://www.notion.so/…" defaultValue={m?.notion_url ?? ""} />
      </label>
      <label className="full">
        Propose de rencontrer
        <textarea name="suggested_contacts" defaultValue={m?.suggested_contacts ?? ""} />
      </label>
      <label className="full">
        Ce qui en est sorti
        <textarea name="outcome" defaultValue={m?.outcome ?? ""} />
      </label>
      <label className="full">
        Actions suivantes (qui me présente à qui, à relancer…)
        <textarea name="next_actions" defaultValue={m?.next_actions ?? ""} />
      </label>
      {m?.offer_id && <input type="hidden" name="offer_id" value={m.offer_id} />}
      <div className="row full">
        <button className="primary">Enregistrer</button>
        {onCancel && <button type="button" onClick={onCancel}>Annuler</button>}
      </div>
    </form>
  );
}
