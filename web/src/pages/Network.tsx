import { useState } from "react";
import { Link, useNavigate } from "react-router-dom";
import type { Introduction, Meeting, Person } from "@jobhunt/core";
import { byMeetingDateDesc, isOverduePlanned, meetingMatches } from "@jobhunt/core/network";
import { api, useApi } from "../api";
import { fmtDate, INTRO_STATUS, MEETING_STATUS, STRENGTH } from "../labels";
import { formData, Loading, Select, useToast } from "../ui";

type Tab = "todo" | "people" | "intros";

export function NetworkPage() {
  const [tab, setTab] = useState<Tab>("todo");
  const [query, setQuery] = useState("");
  const people = useApi<Person[]>("/people");
  const meetings = useApi<Meeting[]>("/meetings");
  const intros = useApi<Introduction[]>("/introductions");
  if (!people.data || !meetings.data || !intros.data) return <Loading error={people.error} loading />;

  const filtered = people.data
    .filter((p) => `${p.name} ${p.company_name ?? ""} ${p.role ?? ""} ${p.tags ?? ""}`.toLowerCase().includes(query.toLowerCase()))
    .sort((a, b) => a.name.localeCompare(b.name));

  return (
    <>
      <h1>Réseau</h1>
      <div className="tabs">
        <button className={tab === "todo" ? "active" : ""} onClick={() => setTab("todo")}>
          Rencontres ({meetings.data.length})
        </button>
        <button className={tab === "people" ? "active" : ""} onClick={() => setTab("people")}>
          Personnes ({people.data.length})
        </button>
        <button className={tab === "intros" ? "active" : ""} onClick={() => setTab("intros")}>
          Qui présente qui
        </button>
      </div>

      {tab === "todo" && <Meetings meetings={meetings.data} people={people.data} onChange={meetings.reload} />}

      {tab === "people" && (
        <>
          <AddPerson onAdded={people.reload} />
          <input type="search" placeholder="Nom, entreprise, rôle, tag…" value={query} onChange={(e) => setQuery(e.target.value)} style={{ margin: "12px 0" }} />
          <div className="grid">
            {filtered.map((p) => (
              <Link key={p.id} to={`/reseau/${p.id}`} className="card">
                <h3>{p.name}</h3>
                <div className="muted small">
                  {[p.role, p.company_name].filter(Boolean).join(" · ")}
                </div>
                {p.strength && <span className="chip small">{STRENGTH[String(p.strength)]}</span>}
              </Link>
            ))}
          </div>
        </>
      )}

      {tab === "intros" && <Intros people={people.data} intros={intros.data} onChange={intros.reload} />}
    </>
  );
}

/** Jour local AAAA-MM-JJ d'une date ISO, pour le filtre « du / au ». */
function localDay(iso: string) {
  const d = new Date(iso);
  const pad = (n: number) => String(n).padStart(2, "0");
  return `${d.getFullYear()}-${pad(d.getMonth() + 1)}-${pad(d.getDate())}`;
}

/** Toutes les rencontres, la plus récente d'abord, avec une ligne « Aujourd'hui » entre les futures et les passées. */
function Meetings({ meetings, people, onChange }: { meetings: Meeting[]; people: Person[]; onChange: () => void }) {
  const [query, setQuery] = useState("");
  const [from, setFrom] = useState("");
  const [to, setTo] = useState("");
  const toast = useToast();
  const byId = new Map(people.map((p) => [p.id, p]));
  const now = new Date();
  const dated = Boolean(from || to);

  const list = meetings
    .filter((m) => meetingMatches(m, byId.get(m.person_id), query))
    .filter((m) => {
      if (!dated) return true;
      if (!m.planned_at) return false;
      const day = localDay(m.planned_at);
      return (!from || day >= from) && (!to || day <= to);
    })
    .sort(byMeetingDateDesc);
  const undated = list.filter((m) => !m.planned_at);
  const future = list.filter((m) => m.planned_at && Date.parse(m.planned_at) >= now.getTime());
  const past = list.filter((m) => m.planned_at && Date.parse(m.planned_at) < now.getTime());
  const overdue = past.filter((m) => isOverduePlanned(m, now)).length;

  async function markSeen(m: Meeting) {
    await api(`/meetings/${m.id}`, { method: "PATCH", body: { status: "seen" } });
    toast(`Rencontre avec ${byId.get(m.person_id)?.name ?? "?"} passée en vue`);
    onChange();
  }
  const row = (m: Meeting) => <MeetingRow key={m.id} m={m} person={byId.get(m.person_id)} now={now} onSeen={() => markSeen(m)} />;

  return (
    <>
      <div className="filters">
        <input type="search" placeholder="Nom, sujet, source, ce qui en est sorti…" value={query} onChange={(e) => setQuery(e.target.value)} />
        <label className="small">
          Du
          <input type="date" value={from} onChange={(e) => setFrom(e.target.value)} />
        </label>
        <label className="small">
          Au
          <input type="date" value={to} onChange={(e) => setTo(e.target.value)} />
        </label>
        {(query || dated) && (
          <button type="button" onClick={() => { setQuery(""); setFrom(""); setTo(""); }}>
            Effacer
          </button>
        )}
      </div>
      {overdue > 0 && (
        <p className="small warn-text">
          {overdue} rencontre{overdue > 1 ? "s" : ""} planifiée{overdue > 1 ? "s" : ""} dans le passé : passe-les en vue si elles ont eu lieu.
        </p>
      )}
      {list.length === 0 && <p className="empty">Aucune rencontre ne correspond.</p>}

      {undated.length > 0 && (
        <>
          <h2>À voir, sans date</h2>
          <div className="stack">{undated.map(row)}</div>
        </>
      )}
      {future.length > 0 && (
        <>
          <h2>À venir</h2>
          <div className="stack">{future.map(row)}</div>
        </>
      )}
      {list.length > 0 && (
        <div className="today-line" role="separator">
          <span>Aujourd'hui · {fmtDate(now.toISOString())}</span>
        </div>
      )}
      {past.length > 0 && <div className="stack">{past.map(row)}</div>}
    </>
  );
}

/** « Sujet · via X » : le sujet, avec la source de la rencontre quand on la connaît. */
export function meetingTitle(m: Meeting) {
  return [m.topic || "Échange", m.source].filter(Boolean).join(" · ");
}

function MeetingRow({ m, person, now, onSeen }: { m: Meeting; person?: Person; now: Date; onSeen: () => void }) {
  const navigate = useNavigate();
  const overdue = isOverduePlanned(m, now);
  const isPast = !!m.planned_at && Date.parse(m.planned_at) < now.getTime();
  return (
    <div
      className={`card clickable${isPast ? " past" : ""}${m.status === "cancelled" ? " cancelled" : ""}`}
      role="link"
      tabIndex={0}
      onClick={() => navigate(`/reseau/${m.person_id}#${m.id}`)}
      onKeyDown={(e) => e.key === "Enter" && navigate(`/reseau/${m.person_id}#${m.id}`)}
    >
      <div className="spread">
        <div>
          <b>{person?.name ?? "?"}</b>
          <span className="muted small"> {person?.company_name && `· ${person.company_name}`}</span>
          <div className="small">{meetingTitle(m)}</div>
          {m.suggested_contacts && <div className="small muted">Propose : {m.suggested_contacts}</div>}
          {m.status === "seen" && m.outcome && <div className="small muted">{m.outcome}</div>}
          {m.notion_url && (
            <a href={m.notion_url} target="_blank" rel="noreferrer noopener" className="small" onClick={(e) => e.stopPropagation()}>
              Débrief Notion ↗
            </a>
          )}
        </div>
        <div style={{ textAlign: "right", flexShrink: 0 }}>
          <span className={`chip${overdue ? " warn" : ""}`}>{MEETING_STATUS[m.status]}</span>
          {m.planned_at && <div className="small muted">{fmtDate(m.planned_at, true)}</div>}
          {overdue && (
            <button
              type="button"
              className="small"
              style={{ marginTop: 6 }}
              onClick={(e) => {
                e.stopPropagation();
                onSeen();
              }}
            >
              Passer en vue
            </button>
          )}
        </div>
      </div>
    </div>
  );
}

function AddPerson({ onAdded }: { onAdded: () => void }) {
  const [open, setOpen] = useState(false);
  const navigate = useNavigate();
  if (!open) return <button className="primary" onClick={() => setOpen(true)}>+ Personne</button>;
  async function submit(e: React.FormEvent<HTMLFormElement>) {
    const p = await api<Person>("/people", { method: "POST", body: formData(e) });
    onAdded();
    navigate(`/reseau/${p.id}`);
  }
  return (
    <form className="card form" onSubmit={submit}>
      <PersonFields />
      <div className="row full">
        <button className="primary">Ajouter</button>
        <button type="button" onClick={() => setOpen(false)}>Annuler</button>
      </div>
    </form>
  );
}

export function PersonFields({ p }: { p?: Person }) {
  return (
    <>
      <label>
        Nom
        <input name="name" required defaultValue={p?.name} />
      </label>
      <label>
        Entreprise actuelle
        <input name="company_name" defaultValue={p?.company_name ?? ""} />
      </label>
      <label>
        Rôle
        <input name="role" defaultValue={p?.role ?? ""} />
      </label>
      <Select name="strength" label="Force du lien" options={STRENGTH} defaultValue={String(p?.strength ?? 1)} />
      <label>
        Anciennes entreprises (séparées par des virgules)
        <input name="past_companies" defaultValue={p?.past_companies ?? ""} />
      </label>
      <label>
        Tags (secteur, sujet…)
        <input name="tags" defaultValue={p?.tags ?? ""} />
      </label>
      <label>
        LinkedIn
        <input name="linkedin_url" type="url" defaultValue={p?.linkedin_url ?? ""} />
      </label>
      <label>
        E-mail
        <input name="email" type="email" defaultValue={p?.email ?? ""} />
      </label>
      <label className="full">
        Notes
        <textarea name="notes" defaultValue={p?.notes ?? ""} />
      </label>
    </>
  );
}

function Intros({ people, intros, onChange }: { people: Person[]; intros: Introduction[]; onChange: () => void }) {
  const toast = useToast();
  const byId = new Map(people.map((p) => [p.id, p]));
  const options = Object.fromEntries([["", "—"], ...people.map((p) => [p.id, p.name])]);

  async function add(e: React.FormEvent<HTMLFormElement>) {
    const f = formData(e);
    await api("/introductions", { method: "POST", body: f });
    toast("Introduction enregistrée");
    (e.target as HTMLFormElement).reset();
    onChange();
  }
  async function setStatus(i: Introduction, status: string) {
    await api(`/introductions/${i.id}`, { method: "PATCH", body: { status } });
    onChange();
  }

  return (
    <>
      <form className="card form" onSubmit={add}>
        <Select name="introducer_id" label="Qui présente" options={options} />
        <Select name="introduced_id" label="À qui" options={options} />
        <Select name="status" label="Statut" options={INTRO_STATUS} defaultValue="to_ask" />
        <label>
          Notes
          <input name="notes" />
        </label>
        <div className="full">
          <button className="primary">Ajouter</button>
        </div>
      </form>
      <div className="stack" style={{ marginTop: 12 }}>
        {intros.map((i) => (
          <div key={i.id} className="card spread">
            <div>
              <Link to={`/reseau/${i.introducer_id}`}>{byId.get(i.introducer_id)?.name ?? "?"}</Link>
              {" → "}
              <Link to={`/reseau/${i.introduced_id}`}>{byId.get(i.introduced_id)?.name ?? "?"}</Link>
              <span className="muted small"> {byId.get(i.introduced_id)?.company_name && `(${byId.get(i.introduced_id)?.company_name})`}</span>
              {i.notes && <div className="small muted">{i.notes}</div>}
            </div>
            <select value={i.status} onChange={(e) => setStatus(i, e.target.value)} style={{ width: "auto" }}>
              {Object.entries(INTRO_STATUS).map(([k, v]) => (
                <option key={k} value={k}>{v}</option>
              ))}
            </select>
          </div>
        ))}
      </div>
    </>
  );
}
