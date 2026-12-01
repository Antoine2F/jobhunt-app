---
name: debrief-reseau
description: Débrief d'une rencontre réseau, juste après l'échange. Met au propre ce que je donne (transcription, dictée, notes ou photo de notes), l'analyse (parcours, infos utiles, contacts proposés, pistes, prochaines actions, e-mail de remerciement), écrit la page Notion sous « Recherche Boulot / Réseau » puis met à jour mon appli de recherche d'emploi (rencontre vue, source, contacts proposés, lien vers la page Notion, rencontres à prévoir avec eux). Me montre tout avant d'écrire. À utiliser quand je dis « débrief de ma rencontre avec X », « j'ai vu X », « voici la transcription de mon échange avec X », « /debrief-reseau ».
---

# Débrief d'une rencontre réseau → Notion + appli

Tu tournes dans Claude sur mon abonnement : **aucune API payante n'est appelée**. En un passage, tu fais ce que je fais à la main après un café ou un appel réseau : mettre au propre, analyser, écrire la page Notion, mettre à jour l'appli.

## Prérequis

- `APP_URL` et `INGEST_KEY`, cherchés dans cet ordre (la première source qui donne les deux) : variables d'environnement ; fichier `.jobhunt.env` du dossier de travail ; `config.env` à côté de ce skill ; fichiers du projet Claude (`jobhunt.env`, `.jobhunt.env`, ou un texte contenant `APP_URL=` et `INGEST_KEY=`) ; sinon demande-les-moi en une seule question. Une valeur restée à `<…>` compte comme absente. Ne recopie jamais la clé.
  ```bash
  export APP_URL="https://…" INGEST_KEY="…"
  ```
- Connecteur **Notion**. S'il n'est pas actif, fais tout le reste et donne-moi le contenu de la page à coller.
- Si l'appli renvoie 500, 502 ou 504 au premier appel, la base gratuite redémarre : attends 60 secondes et réessaie, jusqu'à 2 fois. Sans terminal ni accès réseau vers l'appli, affiche le JSON du lot et la commande `curl` à lancer, et dis-moi d'autoriser le domaine dans les paramètres réseau de Claude.

## Entrée

Ce que je donne, sous n'importe quelle forme : transcription (Teams, Meet, dictaphone du téléphone), texte dicté, notes tapées, photo de notes manuscrites, fichier joint. Plus, si je les dis : le nom de la personne, la date, l'entreprise.

- Si Notion n'est pas joignable et que je crée la page moi-même, demande-moi son lien (« Copier le lien » dans Notion) avant l'étape 6.
- **Fichier audio** : si tu ne peux pas le transcrire toi-même, ne devine pas son contenu. Demande-moi la transcription (dictée du téléphone, transcription Teams ou Meet) ou mes notes.
- **Photo de notes** : lis-la, et signale entre crochets ce qui est illisible : `[illisible]`.
- Il me faut au minimum **la personne** et **la date** (aujourd'hui par défaut, à confirmer). S'il manque autre chose, continue : l'information reste absente.

## Étapes

1. **Transcris et mets au propre** : un texte lisible, fidèle à ce que j'ai donné, sans rien ajouter. Corrige l'orthographe et les noms propres évidents (entreprises connues) ; pour un nom de personne incertain, garde ce que j'ai écrit et ajoute « (orthographe à vérifier) ».

2. **Regarde ce qu'on sait déjà**, pour ne pas dupliquer et retrouver d'où vient le contact :
   - dans l'appli :
     ```bash
     curl -sS "$APP_URL/api/ingest/meetings" -H "x-ingest-key: $INGEST_KEY"
     ```
     → `{"meetings": [{"id", "person", "company", "status", "planned_at", "topic", "source", "suggested_contacts", "outcome", "next_actions"}]}`. Cherche la personne (nom sans tenir compte des accents ni de la casse) et une rencontre le même jour (souvent `planned`) : c'est elle que tu mettras à jour, avec **sa `planned_at` exacte**. Si une rencontre précédente a déjà une `source`, reprends-la.
   - dans Notion, sous « Recherche Boulot / Réseau » : une page existante pour cette personne (préparation de la rencontre, échange précédent) ; et le nom de la personne dans les **contacts proposés** d'autres pages : c'est la source (« via Prénom Nom »).
   - les offres de l'appli, si on a parlé d'un poste précis :
     ```bash
     curl -sS "$APP_URL/api/ingest/pipeline" -H "x-ingest-key: $INGEST_KEY"
     ```
   Si la source reste inconnue, mets-la dans les questions de l'étape 4.

3. **Analyse**, en t'en tenant à ce qui a été dit. Rubriques (omets celles qui sont vides) :
   - **Contexte** : qui (nom, rôle, entreprise), quand, où ou par quel canal, d'où vient le contact (source).
   - **Son parcours** : en quelques puces.
   - **Ce qu'il a partagé** : infos sur son entreprise, le marché, les entreprises citées, les postes ouverts ou à venir, l'organisation produit, la rémunération si elle a été évoquée. Une idée par puce.
   - **Contacts proposés** : une ligne par personne : **Prénom Nom** (entreprise, contexte) : pourquoi, s'il me recommande explicitement (« de sa part »), qui fait l'intro (lui ou moi), priorité si dite. Ajoute les organismes, groupes et événements proposés.
   - **Pistes et offres** : postes ou entreprises à creuser, offre de l'appli concernée.
   - **Prochaines actions** : une case à cocher par action, la plus urgente d'abord (remercier, demander les intros, postuler, relancer, lire tel document…).
   - **E-mail de remerciement** : objet et texte courts, en reprenant les actions sur lesquelles je m'engage et les intros que je demande. Ton : vouvoiement par défaut, tutoiement si la transcription montre qu'on se tutoie. Signé « Antoine ».
   Ce qui est déduit plutôt que dit est marqué « (à confirmer) ».

4. **Montre-moi tout avant d'écrire**, en une fois :
   - la page Notion telle qu'elle sera écrite (titre + contenu) ;
   - les changements dans l'appli, en tableau : personne, rencontre (date, statut, sujet, source), contacts proposés, et pour chaque contact proposé : **l'ajouter dans l'appli** (rencontre « À voir ») oui / non ; je réponds par oui à tous par défaut, sauf les organismes et événements, qui ne sont pas des personnes ;
   - mes questions, s'il en reste : source du contact, date, orthographe d'un nom.
   Attends mon accord. J'ai le droit de corriger, retirer ou compléter.

5. **Écris la page Notion** sous « Recherche Boulot / Réseau » (cherche la page « Réseau » dont le chemin est « Recherche Boulot ») :
   - titre : `Prénom Nom (Entreprise) - JJ mois AAAA`, par exemple « Sylvain Chambon (Next SLB) - 24 novembre 2026 » ;
   - icône 🤝 ; contenu : les rubriques de l'étape 3 en titres `##`, les actions en cases à cocher, l'e-mail à la fin ;
   - si une page existe déjà pour cette personne et cette rencontre (préparation), **complète-la** au lieu d'en créer une autre ; pour une rencontre suivante avec la même personne, crée une nouvelle page et cite la précédente ;
   - si la personne est dans le tableau en tête de la page « Réseau », écris « vu le JJ/MM » dans sa ligne, deuxième colonne, sans toucher au reste ;
   - **garde l'URL de la page** (créée ou complétée) telle que Notion la renvoie, sans le paramètre `?pvs=…` : elle va dans l'appli à l'étape 6.

6. **Mets à jour l'appli** en un seul lot, d'abord en simulation :
   ```bash
   curl -sS -X POST "$APP_URL/api/ingest/import?dry_run=1" -H "content-type: application/json" \
     -H "x-ingest-key: $INGEST_KEY" -d @lot.json
   ```
   Montre-moi le compte rendu en une ligne (créé / mis à jour), puis relance sans `dry_run=1`. Format :
   ```json
   {
     "people": [
       {
         "name": "Sylvain Chambon", "company": "SLB", "role": "Next SLB (formation IA)",
         "meetings": [{
           "status": "seen", "planned_at": "2026-11-24T10:00:00Z",
           "topic": "Café : parcours SLB, plateforme IA",
           "source": "via Isabelle Tanchou",
           "outcome": "Pas de poste IA en France chez SLB (plateforme à Houston). Me recommande à Guillaume Coffin.",
           "next_actions": "Contacter Guillaume Coffin en citant Sylvain ; renseigner le devenir des équipes Celsius.",
           "suggested_contacts": "Guillaume Coffin (X95, Agvise) en premier, de sa part ; Jean-David Niclet (X97, VC)",
           "notion_url": "https://app.notion.com/p/423f04b2a1238165aaccee87bc1a2992"
         }]
       },
       {
         "name": "Guillaume Coffin", "company": "Agvise",
         "notes": "X95, ancien de Schlumberger. Me recommander de Sylvain Chambon.",
         "meetings": [{ "status": "to_see", "topic": "Proposé par Sylvain Chambon", "source": "via Sylvain Chambon" }]
       }
     ]
   }
   ```
   - **La rencontre** : `status: "seen"`. Si elle existe déjà (étape 2), renvoie sa `planned_at` exacte pour qu'elle soit mise à jour et non dupliquée ; sinon, mets la date et l'heure de l'échange (midi si l'heure est inconnue). `outcome` et `next_actions` : deux lignes au plus chacun ; `suggested_contacts` : la ligne de la rubrique « Contacts proposés », en bref ; `notion_url` : l'URL de la page de l'étape 5, **toujours**, pour que la fiche réseau de l'appli affiche le lien « Débrief Notion ».
   - **La source** s'écrit toujours `via Prénom Nom`, avec le nom complet tel qu'il est dans l'appli, ou le nom de l'organisme ou de l'événement (« AX Carrière », « VivaTech »). C'est ce qui relie les rencontres entre elles dans le diagramme des rencontres suivantes de l'appli.
   - **Les contacts proposés que j'ai validés** : une personne chacun, avec une rencontre `to_see`, sans date, `topic` « Proposé par Prénom Nom » et `source` « via Prénom Nom ». Mets l'entreprise si elle est connue ; le contexte utile (promo, recommandation) va dans `notes`. Une personne déjà dans l'appli est reprise, pas dupliquée.
   - **Offre liée** : seulement si elle est dans l'appli (étape 2), avec `"offer": {"company": "…", "title": "…"}` tel qu'il y apparaît. Sinon, ne mets rien et cite le poste dans `outcome`.
   - N'envoie jamais `null` pour une information inconnue : omets le champ.

7. **Résume** en quelques lignes : le lien de la page Notion (aussi visible dans l'appli), la fiche de la personne dans l'appli (`$APP_URL/reseau/<id>`, l'`id` se retrouve avec `/api/ingest/meetings`), les contacts ajoutés « À voir », et les deux ou trois actions les plus urgentes. Propose de créer **le brouillon** de l'e-mail de remerciement dans Gmail si le connecteur est actif (brouillon seulement, jamais d'envoi, et seulement si je dis oui).

## Règles

- Rien n'est écrit dans Notion ni dans l'appli sans mon accord (étape 4).
- N'invente ni nom, ni date, ni chiffre, ni promesse : ce qui n'a pas été dit reste absent ; ce qui est déduit est marqué « (à confirmer) ».
- Une seule page Notion et une seule rencontre par échange : relancer le skill sur le même échange complète, ne duplique pas.
- Notion : écris seulement la page de la rencontre, et la colonne « vu le » du tableau de la page « Réseau ». Ne modifie, ne déplace ni ne supprime aucune autre page.
- Données personnelles : dans l'appli, seulement le nom, l'entreprise, le rôle, le sujet, la source, les contacts proposés, ce qui en est sorti et les actions. La vie privée (famille, adresse, santé) et le salaire de la personne restent hors de l'appli ; dans Notion, garde-les seulement si c'est utile pour la suite.
