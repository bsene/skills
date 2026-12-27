---
name: tech-hiring
description: >
  Recruter des développeurs et managers tech à l'ère des agents de code : cadrer un poste
  avant de l'ouvrir, concevoir un entretien technique qui évalue le jugement plutôt que
  la syntaxe, raccourcir le process, décider, éviter les biais, retenir les équipes.
  Déclencheurs : "recruter un dev", "entretien technique", "live coding", "fiche de
  poste", "process de recrutement", "product engineer", "période d'essai rompue",
  "rétention", "brief hiring manager". Pas pour chercher une mission freelance (voir
  freelance-tech).
---

# Tech Hiring

Synthèse de posts LinkedIn (2025-2026) : Rudy Onfroy (CTPO), Tanguy Bary et Shirley
Almosni-Chiche (recrutement tech), Julie-Charlotte Londiche, Mathilde Lemée, Christophe
Thibaut. Les
pourcentages cités viennent de ces auteurs et ne sont pas vérifiés ici.

## 1. Cadrer avant d'ouvrir

Le problème est rarement le manque de candidats : on ouvre un poste avant de savoir ce
qu'il doit changer (Almosni-Chiche). Avant le sourcing, savoir répondre :

- Quelle priorité business ce rôle débloque, et comment on le mesurera à 1, 3, 12 mois ?
- Quelles capacités manquent à l'équipe (pas quel titre) ?
- Qui décide, et qui porte la qualité de l'expérience candidat ?

Signaux d'une cible floue (Bary) : besoin de voir 15 candidats, process en 8 étapes,
recrutement de plusieurs mois, périodes d'essai rompues en série. Ce n'est pas de
l'exigence, c'est un défaut de ciblage.

KPI utile : **time to alignment**, jours entre le brief du hiring manager et la
présentation d'un candidat qui lui convient vraiment (cible 0-7 jours, 2-3 semaines pour
un profil rare ; 1 à 5 candidats présentés). Au-delà, le brief est flou (Bary).

## 2. Ce qu'on évalue a changé

Avec l'IA, la connaissance du langage et la vitesse d'écriture valent moins ; le
**jugement** vaut plus : savoir si le code produit est utile, sûr, à garder ; comprendre
pourquoi on le produit ; savoir si on résout le bon problème ; transmettre ; endosser la
responsabilité. Les compétences voyagent entre stacks (comprendre le métier, concevoir,
faire tourner en prod) plus que l'étiquette « dev PHP / Go » (Onfroy, Bary, Londiche).

Exemple d'entretien technique de product engineer (Onfroy) :

| Bloc             | Durée  | Ce qu'on observe                                                   |
| ---------------- | ------ | ------------------------------------------------------------------ |
| Build avec l'IA  | 25 min | Construire vite avec un agent, et ses pratiques (vérif, découpage) |
| System design    | 20 min | Concevoir une solution technique rapidement                        |
| Product design   | 20 min | Concevoir une solution produit à un problème business              |
| Questions larges | 25 min | Produit, UX, archi, langage, usage de l'IA                         |

Question qui sépare : « Qu'as-tu maîtrisé avec l'IA que tu saurais encore faire si elle
disparaissait demain ? » (Thibaut).

Signaux des bonnes embauches (Bary) : posent des questions sur le contexte et les
conditions de réussite (« pourquoi la personne précédente est partie ? », « qu'attends-tu
à 1 mois, 3 mois, 1 an ? ») ; agissent, même imparfaitement ; demandent du feedback ;
expliquent une priorité en 20 secondes ; tiennent leur manager informé ; donnent leur
« mode d'emploi ».

**Échanger d'abord, tester ensuite.** Un test technique vient après une vraie discussion, jamais comme filtre d'entrée, et
se calibre sur le quotidien. Retours de
candidats freelances ([Criulanscy et Alvarez](https://www.youtube.com/watch?v=ubgBZSVgLuU)) :

- Ne pas évaluer une difficulté que l'équipe rencontre une fois tous les six mois.
- « Refaire Tinder en 3 heures, testé et en Clean Architecture » favorise ceux qui ont déjà fait l'exercice.
- Le débrief compte plus que le code : qu'a compris la personne, qu'a-t-elle laissé de côté et pourquoi ?
- Demander aussi comment éviter que le problème revienne, pas seulement comment le résoudre.
- Langage mal connu ? Faire expliquer au tableau un projet passé ; Criulanscy a décroché ainsi un stage JavaScript.

## 3. Biais et formats

- L'entretien évalue souvent un ressenti (« pas eu le feeling »), pas une compétence.
  Rendre les critères explicites et les noter séparément (Bary).
- Un test chronométré peut sous-évaluer durablement un profil neuroatypique (TDAH,
  autisme) très performant en conditions réelles ; proposer un format alternatif
  (travail réel, période d'observation) et ne pas figer le salaire sur le seul test
  (Almosni-Chiche).
- Les tests historiques taillés pour un seul profil ont écarté les autres ; diversifier
  les formats (Lemée).
- L'IA peut trier et résumer ; elle ne décide jamais seule d'un rejet, et ne remplace
  pas le feedback humain au candidat (Almosni-Chiche).

## 4. Décider

Après une période d'essai rompue, trois réflexes nuisibles : changer tout le profil,
sur-exiger, ne plus oser décider (on ajoute deux entretiens). Résultat : 6 mois
d'inaction et une équipe qui s'épuise. Un candidat rencontré en 3 semaines qui coche
85 % des cases : faire l'offre (Bary).

Dire honnêtement la culture : une organisation informelle, sans PM ni QA, avec beaucoup
d'autonomie, ne convient pas à quelqu'un qui veut un cadre structuré et purement
technique. Le dire en entretien évite le départ à 1 an (Onfroy).

## 5. Sourcing et rétention

- L'outbound de masse (InMails, outils « IA first ») fait monter les coûts sans le taux
  de réponse ; la qualité du message et du ciblage prime sur le volume (Bary).
- Le recrutement le moins cher : écouter ses équipes. Les salariés « en manque
  d'écoute » pensent bien plus souvent à partir (Bary).
- Les devs s'ennuient quand l'IA leur retire le problème à résoudre : leur confier le
  jugement, la transmission aux juniors, la responsabilité d'un périmètre (Bary).
- Juniors : un mentor senior coûte du temps, pas une augmentation, et ils le demandent
  (Bary).
- Le pairing, le mob et la relecture croisée servaient aussi à construire un modèle
  mental commun ; « on a Claude Code » ne remplace pas ça (Lemée).

## Benchmark

Scenario: `.benchmarks/scenarios/tech-hiring-001-technical-test.md` · Run: 2026-12-27, deepseek-v4.1-flash-1214, graded by the same model · Log: `.benchmarks/runs/2026-12-27-podcast-tech/`

| Model                    | Without | Previous skill | With     |
| ------------------------ | ------- | -------------- | -------- |
| deepseek-v4.1-flash-1214 | 50% (3) | 56% (3)        | 100% (6) |

> **PASS (run 2026-12-27)**. Number of runs in brackets. The first draft scored 83%; the order "talk, then test" was then made explicit, on this same scenario.
