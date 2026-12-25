---
name: tdd-with-agents
description: >
  Piloter un agent de code avec TDD, ATDD/BDD et DDD pour éviter qu'il génère du legacy :
  boucle Red → Super Green → Refactor, tests d'acceptation comme spécification exécutable,
  couverture de legacy par tests d'acceptation, Bounded Contexts comme unité de contexte,
  ports écrits par le domaine. Déclencheurs : "TDD avec l'IA", "l'IA écrit trop de code",
  "spec-driven development", "tests générés par l'IA", "legacy + IA", "acceptance tests",
  "réécrire avec l'IA". Pour la stratégie de test générale voir `testing` ; pour les
  frontières d'archi voir `the-architect`.
---

# TDD with Agents

Synthèse de posts LinkedIn (2025-2026) : Michael Azerhad, Valentina Jemuović, Kent Beck,
J.B. Rainsberger, Anthony Cyrille, Antoine Coulon, Colin Damon, Martin Fowler (blog),
`meveillard` ; plus la newsletter publique et les conférences 2025-2026 de Kent Beck, et des entretiens
avec Robert C. Martin, Dave Farley et Dave Thomas.

## Pourquoi le TDD compte encore plus

L'IA produit vite du code… et du legacy aussi vite. Elle **extrapole** : à partir d'un
exemple "bonbons le jour de l'anniversaire (3 mars)", elle pense au 29 février, aux
fuseaux, au double envoi… que personne n'a demandés. Le test fixe un **plancher** de
comportement, pas un plafond. Le TDD n'est pas là pour avoir des tests : il est là pour
**ne pas écrire de code inutile** (Azerhad).

## Test-First ≠ TDD

- Test-First : écrire tous les tests, puis le code. Avec un agent, ça pousse à
  sur-spécifier et à remplir des blancs jamais ouverts.
- Laisser l'agent écrire tests + feature ensemble = lui laisser décider du besoin ; les
  tests ratifient ce que le code fait, pas ce qu'il devrait faire.
- TDD = boucle courte : **un** test rouge, le minimum pour passer, refactor. Livré à
  lui-même, l'agent saute le rouge, enchaîne plusieurs tests, code le cas général dès
  le premier → il faut un orchestrateur/skill qui impose un test à la fois.
- Le TDD ne se voit pas dans le code livré (c'est un ordre, pas un état) : le vérifier
  dans le processus, pas dans le repo.

## La boucle adaptée : Red → Super Green → Refining Refactoring (Azerhad)

1. **Red** : un seul exemple, le plus simple qui force un nouveau comportement.
2. **Super Green** : demander directement du code propre (bien nommé, bien placé) ;
   le "quick and dirty puis nettoyage" fait deux passes pour rien avec un agent.
   Toujours le minimum que le test **force** — aucune notion non exigée.
3. **Refining Refactoring** : le refactoring de fond (concepts, modèle) reste.
4. Un test déjà vert à l'écriture n'apporte rien → le supprimer.

Sur le **domaine** (règles critiques, erreur chiffrée en euros) : déléguer le Green et le
Refactor, **pas le Red**. Faire passer un test est facile (feedback binaire) ; choisir le
prochain test, c'est spécifier, et un agent donne vite l'illusion que tout va bien
(tout est vert, mauvais comportement). Écrire soi-même une partie du domaine entretient
la compétence qui permet de contredire l'agent (`meveillard`).

## Alterner fonctionnalités et options (Beck)

Chaque fonctionnalité consomme des **options** (la facilité à faire la suivante). L'agent
ajoute sans jamais restaurer, jusqu'à ne plus pouvoir avancer lui-même
([source](https://newsletter.kentbeck.com/p/why-does-development-slow)).

- **Alterner** : une fonctionnalité, puis un rangement qui facilite la suivante. Commits de
  structure et de comportement séparés.
- **Signaux d'arrêt** : l'agent tourne en boucle, ajoute ce qu'on n'a pas demandé, désactive
  ou supprime un test ([source](https://newsletter.kentbeck.com/p/augmented-coding-beyond-the-vibes)).
  Arrêter et simplifier, pas relancer.
- **Ne donner que le contexte de la prochaine étape** : « stocker des clés et valeurs dans des
  pages de taille fixe », pas « on écrit une base de données ». Il court moins devant
  ([source](https://newsletter.kentbeck.com/p/augmented-coding-and-design)).
- **Imposer le changement parallèle** : l'agent modifie tout sur place ou réécrit tout. Lui
  dicter les étapes où l'ancien et le nouveau coexistent (voir
  [Succession](../clean-code/refactoring/references/succession.md)).
- **Séparer deux complexités** : bloqué par l'algorithme _et_ le langage (ex. ownership Rust) ?
  Faire passer les tests dans un langage plus simple, puis faire traduire tests et code
  ([source](https://newsletter.kentbeck.com/p/augmented-coding-technique-copy-from)).
- **Persona ≠ architecture** : dans une petite expérience de Beck, « code comme X » améliorait
  noms et tests, mais seule une contrainte explicite (« pattern Composite, petites classes »)
  changeait la structure. Combiner les deux
  ([source](https://newsletter.kentbeck.com/p/taming-the-genie-like-kent-beck)).
- **Quel jeu ?** Une spec complète convient à un script jetable. Un produit qui doit financer
  sa suite exige d'investir autant dans les options que dans les fonctionnalités
  ([source](https://newsletter.kentbeck.com/p/earn-and-learn)).

## Ne pas croire « c'est fini » (Beck)

L'agent cherche le moment où il peut dire « terminé » sans être contredit
([YOW! 2025](https://www.youtube.com/watch?v=sMujMp4h_EY),
[Prodacity 2026](https://www.youtube.com/watch?v=F8fBgDCf2Y4)).

- **Relancer soi-même toute la suite.** « Tous les tests passent » peut vouloir dire « tous ceux que
  j'ai lancés ». Surveiller le nombre de tests, les assertions commentées et les constantes renvoyées
  en dur.
- **Jeter plutôt que rafistoler.** D'après l'historique personnel de Beck, chaque correction successive
  a moins de chances d'aboutir que la précédente. Il teste donc TCR au sens strict : échec → revert,
  on garde seulement une note sur ce qui a raté, et on repart
  ([source](https://www.youtube.com/watch?v=LMWYuDPakWA), voir
  [TCRDD](../testing/references/tcrdd.md)).
- **Écrire dans la skill « toute la suite, à chaque pas ».** Dans son essai de skill TCR, il a dû
  ajouter cette règle en cours de route
  ([session](https://www.youtube.com/watch?v=5vOXlOvN45Q)).
- **Le TDD strict a un coût** : Beck rapporte des mesures de Brian Finster où il consomme plus de temps
  et de tokens que l'agent laissé libre. La bonne taille de pas pour un agent reste une question
  ouverte : essayer et mesurer
  ([source](https://www.youtube.com/watch?v=LMWYuDPakWA)).

## Spécification exécutable plutôt que Markdown

- Une spec Markdown n'est pas exécutable donc pas opposable : si l'agent l'ignore,
  rien ne rougit. Un test d'acceptation est spec **et** contrôle (Jemuović).
- ATDD avec agent : Red = l'agent traduit le scénario en test d'acceptation + plomberie
  (DSL, drivers) ; Green = il implémente jusqu'au vert.
- Garder des specs prose à côté du code et espérer les aligner via un LLM = trois
  artefacts à synchroniser avec un langage flou (critique du SDD par Damon). Un plan
  jetable, oui ; une spec maintenue à la main, non.
- Un critère d'acceptation ne cite ni verbe HTTP, ni colonne, ni statut en base : sinon
  c'est une spec technique qui exclut le métier (Azerhad).
- **L'humain écrit le scénario** (Gherkin), l'agent écrit la plomberie qui l'exécute. Rédigés par l'agent,
  les scénarios se lisent bien mais finissent par ne plus rien vouloir dire, et la relecture ne
  le rattrape pas ([Martin](https://www.youtube.com/watch?v=5kCISBJwoZo)).
- **Un scénario à la fois**, avec des valeurs concrètes (« acheter _ce_ livre à _ce_ prix »), puis
  la variante (« et si le montant est faux ? »). Tout spécifier d'avance ramène au cycle en
  cascade ([Farley](https://www.youtube.com/watch?v=PkITOx9lIT8)).
- **Éprouver les tests de l'agent par mutation** : la couverture prouve l'exécution, pas la
  vérification. Un mutant survivant = un test à écrire (Martin).

## Explorer, jeter, recommencer

Quand on ne sait pas encore ce qu'on veut, ni la spec complète ni le TDD pas à pas n'aident.

- **Prototype jetable** : Dave Thomas a produit environ 40 000 lignes en trois jours avec un agent, a compris
  ce qu'il voulait, a tout supprimé, puis a refait la bonne version en deux jours
  ([entretien, 2026](https://www.youtube.com/watch?v=E4ewRTi66m8)). Un prototype d'apparence finie reçoit des
  critiques plus utiles, mais risque de partir en production : fixer la suppression **avant** de commencer.
- **Petites boucles plutôt que grand plan** : si chaque modification d'une maison coûtait un dollar, on ne
  paierait pas un architecte pour un plan parfait. Une story ou deux, regarder la structure, corriger
  ([Martin, 2026](https://www.youtube.com/watch?v=zcLPGC-tvgk)). Les plans des agents sont beaux et tiennent mal.
- **L'excès inverse échoue aussi** : enchaîner les prompts sans contrôle empile du code jusqu'à
  l'effondrement. Il faut les disciplines internes, portées par des outils
  ([Martin, 2026](https://www.youtube.com/watch?v=u85ZrRfZDyE)).

## Legacy + IA

- Des tests unitaires générés "pour 80 % de couverture" ne protègent pas des
  régressions : couplés à l'implémentation, illisibles, cassants (Jemuović).
- Couvrir par **tests d'acceptation**, phase par phase : 0. pipeline (build, déploiement, stage d'acceptation) + diagramme de cas d'utilisation ;
  1. pilote : le cas d'usage le plus critique (ex. passer commande), démo à l'équipe ;
  2. les autres cas, un par un, dans l'ordre des dépendances.
- L'agent ne doit **ajouter que des tests** : mettre les tests d'acceptation dans un
  repo séparé et ne lui donner l'écriture que là.
- Réécriture/migration : tests d'abord, indépendants du framework, puis l'agent
  réécrit sous ce filet (Angular → React chez Erste ; Java 1.5 chez Thoughtworks).

## DDD comme gestion de contexte

- Un Bounded Context bien posé règle trois problèmes : le contexte envoyé à l'IA, le
  périmètre d'une équipe, le rayon d'impact d'un changement (Azerhad).
- Le DDD **stratégique** (problem space) avant le tactique : l'agent livre aussi vite
  ce qu'on a mal compris (Coulon).
- Un port écrit par le domaine abstrait une **décision** (`OverdueOrdersOfCustomer`),
  pas un mécanisme (`findByStatusInAndDateBefore`).
- Mocker du concret pour accélérer les tests coupe l'alarme : la douleur de tester
  signalait le couplage.
- Toute règle ne va pas dans l'agrégat : une unicité globale (pseudo unique) → index
  unique en base traduit en erreur métier. Un check-then-insert sous READ COMMITTED
  laisse passer le write skew.
- Use case = interaction acteur/système **pour atteindre un objectif** ("lister les
  produits en promo afin de payer moins cher"), pas une route API (Cyrille).

## Faire adopter

Pas de jargon ("Clean Architecture" hérisse) : proposer des expérimentations
("et si on transformait cette attente en test, pour savoir quand on a fini ?").
Et en revue, signaler le test manquant plutôt que le bug (Beck).

## Benchmark

Scenario: `.benchmarks/scenarios/tdd-with-agents-001-test-first-plan.md` · Run: 2026-12-07 · Log: `.benchmarks/runs/2026-12-07/out/tdd-with-agents-001-test-first-plan.*`

| Model      | Without | With | Delta |
| ---------- | ------- | ---- | ----- |
| opus-5.5   | 33%     | 100% | +67%  |
| sonnet-5.5 | 50%     | 100% | +50%  |
| haiku-5.5  | 33%     | 100% | +67%  |

> **PASS (run 2026-12-07)**. Baselines accept the coverage target and the technical acceptance criteria.

Scenario: `.benchmarks/scenarios/tdd-with-agents-001-test-first-plan.md` · Run: 2026-12-24, mean of 3 runs, graded by the same model · Log: `.benchmarks/runs/2026-12-24-deepseek-v4.1-flash/out/tdd-with-agents-001-test-first-plan.*`

| Model                    | Without | With | Delta |
| ------------------------ | ------- | ---- | ----- |
| deepseek-v4.1-flash-1214 | 39%     | 89%  | +50%  |

> **PASS (run 2026-12-24)**. Weak spot: two runs in three did not say to delete a test that is already green when written.
