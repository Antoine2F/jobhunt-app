---
name: maj
description: Mise à jour complète de mon appli de recherche d'emploi. Lance la veille des nouvelles offres, puis lit mes e-mails et mon agenda pour repérer les candidatures que j'ai envoyées, les retours positifs ou négatifs (sur la candidature et sur chaque étape des pistes) et mes rencontres réseau (complétées avec mes notes Notion : source, contacts proposés), me montre les changements et les enregistre. À utiliser quand je dis « fais la maj », « mets à jour l'appli », « /maj ».
---

# Mise à jour de l'appli (veille + suivi des candidatures + réseau)

Tu tournes dans Claude sur mon abonnement : **aucune API payante n'est appelée**. Ce skill fait en un passage ce que je ferais à la main dans l'appli.

## Rappel : le parcours d'une offre dans l'appli

Nouvelle › À postuler › **Postulé** › **Piste** › Offre acceptée.
- **Postulé** : en attente retour, retour positif (devient une piste), retour négatif (« CV refusé »).
- **Piste** : des étapes nommées `Step 1 (HR)`, `Step 2 (Recr. Mgr)`, `Step 3 (UC)`, `Step 4 (culture)` par défaut (renommables, on peut en ajouter). Chaque étape est **à planifier**, **en attente retour** (l'entretien a eu lieu), **retour positif** ou **retour négatif** (la piste passe « en échec »). L'étape en cours est la première sans retour positif.

## Prérequis

- `APP_URL` et `INGEST_KEY`, cherchés comme dans `nouvelle-offre-jobhunt` (variables d'environnement, `.jobhunt.env` du dossier de travail, `config.env` à côté de ce skill, fichiers du projet Claude, sinon demande-les-moi). Ne recopie jamais la clé.
- Connecteur **Gmail** ; connecteur **Google Agenda** s'il est actif (sinon, travaille sans et dis-le).
- Connecteur **Notion** pour les notes de rencontres réseau (page « Recherche Boulot / Réseau » et ses sous-pages) et les pages des offres (sous « Recherche Boulot ») ; s'il n'est pas actif, dis-le et pose-moi directement les questions réseau de l'étape 7.
- Si l'appli renvoie 500, 502 ou 504 au premier appel, la base gratuite redémarre : attends 60 secondes et réessaie, jusqu'à 2 fois.

## Étapes

1. **Veille des nouvelles offres** : suis le skill `veille-offres` (étapes 1 à 6, sans son résumé final). Garde ses chiffres pour le résumé.

2. **Ce qui est en cours dans l'appli** :
   ```bash
   curl -sS "$APP_URL/api/ingest/pipeline" -H "x-ingest-key: $INGEST_KEY"
   ```
   → `{"offers": [{"id", "title", "company", "url", "notion_url", "category": "to_apply" | "waiting" | "lead", "state", "steps": [{"id", "name", "result", "scheduled_at"}]}]}`.

3. **Lis les e-mails des 14 derniers jours** (ou depuis la date que je donne), hors alertes d'offres déjà traitées par la veille. Recherches Gmail, à combiner avec `after:AAAA/MM/JJ` :
   - **candidatures envoyées** : `in:sent (candidature OR CV OR application OR "lettre de motivation")`, et les confirmations `("votre candidature" OR "your application" OR "thank you for applying" OR "candidature bien reçue")` ;
   - **retours** : `(entretien OR interview OR "vos disponibilités" OR "your availability" OR "next step" OR "prochaine étape" OR calendly OR "échanger")` et `(malheureusement OR unfortunately OR "pas donner suite" OR "not moving forward" OR "other candidates" OR "autres candidats")` ;
   - **réseau** : échanges avec des personnes (pas des recruteurs) pour un café, un déjeuner, un appel.
   Écarte les e-mails déjà traités par une maj précédente :
   ```bash
   curl -sS -X POST "$APP_URL/api/ingest/unseen" -H "content-type: application/json" \
     -H "x-ingest-key: $INGEST_KEY" -d '{"ids": ["<id1>", "<id2>"]}'
   ```
   **Google Agenda** (14 jours passés et 14 à venir) : événements avec une entreprise suivie (entretiens), ou avec une personne (rencontres réseau).

4. **Rencontres réseau : infos dans Notion.** Liste les rencontres déjà dans l'appli :
   ```bash
   curl -sS "$APP_URL/api/ingest/meetings" -H "x-ingest-key: $INGEST_KEY"
   ```
   → `{"meetings": [{"id", "person", "company", "status", "planned_at", "topic", "source", "suggested_contacts", "outcome", "next_actions"}]}`.
   Pour chaque rencontre réseau trouvée à l'étape 3, et pour chaque rencontre `seen` de l'appli dont `suggested_contacts`, `source` ou `notion_url` est vide, cherche dans Notion (recherche sur le nom de la personne, sous « Recherche Boulot / Réseau » ; la page « Réseau » liste aussi des noms avec « vu le JJ/MM ») la page de la rencontre et retiens, **en bref** :
   - `suggested_contacts` : qui la personne me propose de rencontrer (« Prénom Nom (entreprise, contexte) ; … », avec la priorité si elle est dite) ;
   - `source` : d'où vient la rencontre, quand on la connaît : `via Prénom Nom` (la personne qui me l'a présentée ou suggérée : regarde aussi les contacts proposés dans les autres pages Réseau), ou l'organisme / l'événement (« AX Carrière », « VivaTech », « LinkedIn ») ;
   - `outcome` et `next_actions` s'ils sont vides dans l'appli : deux lignes au plus chacun ;
   - `notion_url` s'il est vide : l'URL de la page de débrief de cette rencontre, telle que Notion la renvoie, sans `?pvs=…`. La fiche réseau de l'appli affiche alors le lien « Débrief Notion ».
   Écris toujours la source sous la forme `via Prénom Nom` avec le nom complet tel qu'il est dans l'appli : c'est ce qui relie la rencontre à celle d'où elle découle (diagramme des rencontres suivantes sur la fiche).
   **Si Notion ne dit rien** sur une rencontre passée (pas de page, ou ni contacts proposés ni source), ne devine pas : ajoute-la à la liste « questions réseau » de l'étape 7.

5. **Offres : page principale dans Notion.** Pour chaque offre de l'étape 2 dont `notion_url` est vide, cherche dans Notion, sous « Recherche Boulot », la **page principale** de l'offre ou de l'entreprise : celle qui porte le nom de l'entreprise (« Pennylane », « Doctolib »), ou de l'entreprise et du poste, et qui sert au suivi de la candidature. Ce n'est pas une page de débrief réseau, de préparation d'entretien ou une sous-page : si l'une d'elles renvoie à la page principale (mention « voir la page Pennylane »), suis le lien. Retiens son URL telle que Notion la renvoie, sans `?pvs=…`.
   - Une seule page évidente : propose-la dans le tableau de l'étape 7.
   - Plusieurs pages possibles (deux postes dans la même entreprise, par exemple) : choisis celle qui cite le poste ; sinon mets l'offre dans « à vérifier » avec les pages candidates.
   - Aucune page : ne crée rien et ne cite pas l'offre (elle n'a peut-être pas de page).

6. **Rattache chaque fait à une offre** de l'étape 2 (entreprise, intitulé, recruteur). En cas de doute, ne devine pas : mets-le dans « à vérifier ». Déduis le changement :

   | Fait | Offre | Changement |
   |---|---|---|
   | J'ai envoyé ma candidature (ou accusé de réception) | à postuler | → Postulé (`move` `{"step": "applied"}`) |
   | Idem, offre absente de l'appli | — | nouvelle offre au stage `applied` (import, voir plus bas) |
   | Invitation à un entretien, demande de disponibilités | en attente retour | → Piste (`{"step": "lead"}`) ; l'étape 1 reste à planifier |
   | Refus après candidature | en attente retour | → CV refusé (`{"exit": "lost"}`) |
   | Entretien passé (date passée dans l'agenda ou dans l'e-mail) | piste | étape concernée → `waiting`, avec sa date |
   | Invitation à l'étape suivante | piste | étape précédente → `positive` (l'étape suivante reste à planifier) |
   | Refus après un entretien | piste | étape concernée → `negative` (la piste passe en échec) |
   | Étape non prévue (ex. entretien CEO) | piste | ajoute l'étape, puis renseigne-la |
   | Café, déjeuner, appel avec une personne | — | rencontre réseau `seen` (passée) ou `planned` (à venir), avec sa source si connue |
   | Rencontre `planned` dont la date est passée | — | → `seen` si l'agenda ou un e-mail le confirme, sinon « à vérifier » |
   | Infos trouvées dans Notion (étape 4) | — | `source`, `suggested_contacts`, `notion_url` (et `outcome`, `next_actions` s'ils sont vides) |
   | Page principale trouvée dans Notion (étape 5) | toute offre suivie | lien Notion de l'offre (`notion_url`) |

   L'étape concernée d'une piste est l'étape en cours, sauf si l'e-mail en nomme clairement une autre (« entretien avec le manager » → `Step 2 (Recr. Mgr)`). Ne recule jamais une offre (une piste ne redevient pas « postulé ») sans me le demander.

7. **Montre-moi le tableau des changements** avant d'écrire : offre, changement, preuve (expéditeur, date, objet de l'e-mail ou titre de l'événement, ou page Notion), puis la liste « à vérifier », puis les **questions réseau** : pour chaque rencontre passée sans info dans Notion, demande-moi qui la personne m'a proposé de rencontrer et d'où vient le contact (une ligne par rencontre : « Prénom Nom, JJ/MM : qui te propose-t-il de rencontrer ? qui te l'a présenté ? »). Attends mon accord et mes réponses ; j'ai le droit de corriger ou de retirer des lignes, ou de ne pas répondre (le champ reste vide).

8. **Enregistre** ce que j'ai validé :
   - avancer ou arrêter une offre :
     ```bash
     curl -sS -X POST "$APP_URL/api/ingest/offers/<id>/move" -H "content-type: application/json" \
       -H "x-ingest-key: $INGEST_KEY" -d '{"step": "lead"}'
     ```
   - retour d'une étape de piste (date et interlocuteurs si connus) :
     ```bash
     curl -sS -X POST "$APP_URL/api/ingest/steps/<step_id>/result" -H "content-type: application/json" \
       -H "x-ingest-key: $INGEST_KEY" -d '{"result": "waiting", "scheduled_at": "2026-10-20T14:00:00Z", "interviewers": "Prénom Nom (HRBP)"}'
     ```
   - ajouter une étape : `POST $APP_URL/api/ingest/offers/<id>/steps` avec `{"name": "Step 5 (CEO)"}` ;
   - lien vers la page principale de l'offre dans Notion :
     ```bash
     curl -sS -X PATCH "$APP_URL/api/ingest/offers/<id>" -H "content-type: application/json" \
       -H "x-ingest-key: $INGEST_KEY" -d '{"notion_url": "https://app.notion.com/p/414f04b2a123817eb8e3c91d711cd7ae"}'
     ```
     Pour une offre ajoutée par l'import (absente de l'appli), fais-le après l'import, avec l'`id` relu dans `/api/ingest/pipeline` ;
   - offres absentes de l'appli et rencontres réseau : un seul lot `POST $APP_URL/api/ingest/import` au format du skill `reprise-historique` (simule d'abord avec `?dry_run=1`), par exemple :
     ```json
     {
       "processes": [{ "company": "Alma", "title": "Lead PM", "url": "https://…", "applied_at": "2026-10-15T09:00:00Z", "stage": "applied" }],
       "people": [{ "name": "Prénom Nom", "company": "Pigment",
                    "meetings": [{ "status": "seen", "planned_at": "2026-10-16T12:30:00Z", "topic": "Déjeuner : équipe produit Pigment",
                                   "source": "via Hugo Venturini",
                                   "notion_url": "https://app.notion.com/p/3edf04b2a123800ca0cbde1143c83169",
                                   "suggested_contacts": "Eleonore Crespeau (Pigment) ; Daphné Popin (Dust)",
                                   "offer": { "company": "Pigment", "title": "Head of Product" } }] }]
     }
     ```
     Une rencontre déjà dans l'appli est mise à jour si elle a la même personne et la même date (à la minute) : renvoie sa `planned_at` telle que `/api/ingest/meetings` la donne, avec seulement les champs à compléter (`status`, `source`, `suggested_contacts`…).
   - enfin, marque comme traités les e-mails lus (même ceux qui n'ont rien donné) :
     ```bash
     curl -sS -X POST "$APP_URL/api/ingest/seen" -H "content-type: application/json" \
       -H "x-ingest-key: $INGEST_KEY" -d '{"ids": ["<id1>", "<id2>"], "source": "maj"}'
     ```

9. **Résume** en quelques lignes : nouvelles offres (veille), candidatures passées en « postulé », nouvelles pistes, retours positifs et négatifs, rencontres réseau ajoutées ou complétées (source, contacts proposés, lien Notion), offres reliées à leur page Notion, points à vérifier, et le lien `$APP_URL/`.

## Règles

- Lecture seule sur Gmail, l'agenda et Notion : ne marque rien comme lu, ne réponds à rien, ne crée ni ne modifie aucun événement.
- Rien n'est écrit dans l'appli sans ma validation du tableau (étape 7).
- N'invente ni date ni nom : une information absente reste absente.
- Données personnelles : pour les rencontres, seulement le nom, l'entreprise, le rôle, l'objet, la source et les contacts proposés (en bref, sans détails privés comme la famille ou le salaire).
