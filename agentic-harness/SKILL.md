---
name: agentic-harness
description: >
  Mettre en place ou auditer le "harness" autour d'agents de code (Claude Code, Codex…) :
  validations automatiques, worktrees parallèles, file d'issues agent-ready, revue par
  preuves plutôt que relecture ligne à ligne, permissions et sécurité des tool calls,
  AGENTS.md minimal. Déclencheurs : "harness", "agents en parallèle", "worktree",
  "faut-il relire le code de l'IA", "agent autonome", "bypass permissions", "loop",
  "software factory". Pas pour la discipline TDD/DDD elle-même (voir tdd-with-agents).
---

# Agentic Harness

Synthèse de posts LinkedIn (2025-2026) de praticiens qui livrent avec des agents :
Colin Damon, Michael Azerhad, Milan Jovanović, Mathieu (mathieuhq), Mathieu Kahlaoui,
Anthony Cyrille, Antoine Coulon, Bruno Boucard, Nicolas Martignole, Johan Leroch, Kent Beck,
Marek Kalnik, Thomas Pierrain, Christophe Thibaut, `meveillard` ; plus le workflow publié de
Randal Schwartz ([gist](https://gist.github.com/RandalSchwartz/598a1f2b5760a23c1d70b57e9e85393f),
[série](https://dev.to/randalschwartz/series/44156)).

Pour aller plus loin : [vérification et contexte](references/verification-and-context.md)
(CRAP et mutation testing, Dagger, usine logicielle, livrer sans validation humaine, désaccord sur la
relecture, code jetable et logiciel pilotable par agent, grille CAFE(S), rituels/tactiques/valeurs, dette cognitive et d'intention).

## Principe central

Un agent qui ne peut pas vérifier son propre travail crée du travail pour vous.
Le harness = **guides** (feedforward : règles, skills, types, DSL) + **capteurs**
(feedback : tests, typecheck, lint, règles d'archi, CI). Une codebase propre est la
_cible_, pas le harness : elle montre des exemples mais ne dit pas ce qui est
intentionnel, toléré ou interdit (Kahlaoui).

Le harness est à l'agent ce que le code source est à l'app : il se maintient. Deux couches
(Pierrain) : **prescriptive** (règles, skills, le plus court possible, chargée à chaque
tâche) et **explicative** (pourquoi ces règles, chargée seulement quand on travaille sur le
harness). Charger le « pourquoi » à chaque tâche coûte des tokens et dégrade la tâche.

## Checklist d'un harness

1. **Règles d'architecture exécutables** : le domaine ne dépend de rien, la persistance
   seulement dans les adapters secondaires, pas de dépendance directe entre Bounded
   Contexts. Tests d'architecture en CI (ArchUnit, NetArchTest, dependency-cruiser…).
2. **Règles de dev vérifiables** : primitives wrappées, pas de flottants pour l'argent,
   mocks uniquement sur "notre" code (Damon).
3. **Boucle de validation documentée** que l'agent lance seul à chaque itération :
   build + tests + lint. Elle doit coûter du compute, pas des tokens. Même commande en local
   et en CI ([Dagger](references/verification-and-context.md), si les deux divergent).
4. **Signal indépendant** avant d'accepter un patch : analyse statique/sécurité,
   test qui échoue sur l'ancien code et passe sur le fix (Jovanović).
5. **AGENTS.md minimal** : seulement ce que le modèle ne peut pas deviner en lisant le
   code. Instructions stables (le cache casse si le préambule bouge) (Boucard).
6. **Poka-yoke** : chaque erreur d'inattention récurrente (paramètre interdit, convention
   oubliée, duplication) devient un linter custom, pas une remarque de review. Un humain
   fatigué devant une PR de 2 000 lignes ne la verra pas (Kalnik).
7. **Agentic readiness d'abord** : sur une codebase mal structurée, améliorer build, tests,
   docs et conventions avant de déployer l'agent ; ça joue sur le taux de réussite, la
   vitesse et les tokens (Kalnik).
8. **Capitaliser les incidents** : un incident agent corrigé sans mise à jour du harness
   (règle, test, hook) = diagnostic payé plein tarif puis jeté (Pierrain).
   Format qui tient (Schwartz, « scars ») : la blessure (ce qui a cassé), le piège (pourquoi
   l'agent y retombe), le réflexe (la règle), le test qui l'aurait attrapé. Une règle
   vérifiable mécaniquement migre vers un hook ou un lint, puis sort du Markdown.

## Relire ou ne pas relire le code ?

- **Phase 1 – calibrage** : relire beaucoup, pour repérer les biais de l'agent et
  ajuster prompts, skills, hooks. C'est un investissement (Azerhad, Damon).
- **Phase 2 – vue hélicoptère** : relire workflow, direction, décisions de conception.
  Ouvrir des fichiers au hasard, renommer, introduire des objets (Cyrille).
- Ne pas relire ligne à ligne n'est acceptable que si : le **risque** est acceptable,
  l'agent est **contraint** (tests unitaires, intégration, archi, Gherkin) et la
  sortie est **vérifiée** (QA, mutation testing) (Jovanović sur Uncle Bob). Seuils et
  positions opposées : [référence](references/verification-and-context.md).
- Revenir en phase 1 dès qu'on change un élément d'architecture.
- **Critique adversarial en contexte vierge** : un agent neuf, qui n'a pas écrit le diff,
  cherche à le _rejeter_ (intention, tests, archi, rayon d'impact, ce qui n'a
  volontairement pas changé, incidents passés). L'humain ne voit le diff qu'à 0 bloquant
  (Schwartz).
- **Prouver le test** : après le vert, réintroduire le bug (revert temporaire du fix) et
  vérifier que le nouveau test échoue. Sinon le test est tautologique ou sur-mocké
  (Schwartz).
- **Décider en amont, selon le risque**, qui valide : direct en prod (changement d'UI
  simple, couvert par les capteurs) ou validation humaine. « L'humain dans la boucle » qui
  relit sa 10e PR de la journée ne valide plus rien (Ship/Show/Ask agentique, Kalnik).
- **Conversation review** : le tech lead relit avec le dev l'intention du prompt, la façon
  de valider le résultat et le contrôle des étapes d'exécution, pas seulement le diff (Kalnik).
- **REX paiement (100 k paiements/jour)** : maturité par étapes, prompt → harness (tests
  d'intégration, tests d'archi, linters qui interdisent des actions) → boucle d'agents
  spécialisés pilotés par un orchestrateur. Sauter les étapes ne passe pas : il faut d'abord
  comprendre. Plus de relecture ligne à ligne, mais revue de l'intention, des frontières de
  modules et des points critiques (la migration qui bloque la base 45 min). Chaque signal
  devient une vérification de plus. Points de validation humaine dans la boucle : fin de
  plan, d'implémentation, de tests, revue sécurité. Gain mesuré ~4x, pas 10x ; le nouveau
  goulot est la circulation de l'information. Une autre équipe adopte en comprenant le
  pourquoi, pas en copiant le graphe d'agents
  ([Hemery, HelloAsso](https://www.youtube.com/watch?v=e-wCvCStTm0)).
- Garder la capacité de lire le code : le jour de l'incident, un humain devra le faire.
  Ne pas produire plus que ce qu'on peut garantir (Thibaut).
- **La confiance est le goulot** : le code s'accumule plus vite qu'elle, et elle se perd d'un
  coup. Préférer de petits pas vérifiés aux gros lots, et garder des échanges entre humains :
  le mode « un dev seul avec son agent » supprime les occasions de la construire
  (Beck, [Trust Factory](https://newsletter.kentbeck.com/p/trust-factory)).
- **Seul avec un agent, la revue sert à deux choses** : le changement fait-il ce que j'ai
  demandé, et la structure reste-t-elle modifiable, par moi comme par l'agent ? (Beck,
  [Party of One](https://newsletter.kentbeck.com/p/party-of-one-for-code-review)).

## Garder l'humain dans le travail (Beck)

- **Corvée ou effort utile ?** La corvée laisse inchangé : l'automatiser (autorisations répétées,
  versions de bibliothèques). L'effort utile fait progresser : demander à l'agent de **remonter les
  choix** avec leurs compromis au lieu de trancher en silence
  ([source](https://www.youtube.com/watch?v=0T4PdLWDUJ0)).
- **Deux humains, un agent** : le temps d'attente devient du temps de discussion
  ([source](https://www.youtube.com/watch?v=zDzzqfUxJy4)). Un agent qui ne peut pas dire non n'est
  pas un binôme ([source](https://www.youtube.com/watch?v=VnHotYlmyRM)).
- **Mesurer loin de l'effort** : effort → production → changement chez l'utilisateur → mission. Lignes
  et PR sont au début de la chaîne, donc faciles à compter et à truquer
  ([source](https://www.youtube.com/watch?v=F8fBgDCf2Y4)).
- **Coder 10× plus vite dans un tuyau étroit ne livre rien de plus** : cartographier toute la chaîne de
  livraison et chercher les attentes
  ([source](https://www.youtube.com/watch?v=sMujMp4h_EY)).
- **Juniors** : l'agent est un tuteur patient, à vérifier. Demander « qu'as-tu appris ? » avant le
  ticket suivant ; Beck s'attend à ce que l'apprentissage raccourcisse (même source).
- **Explorer ou exploiter ?** L'agent excelle à essayer des idées jetables. Sur un système en
  croissance ou mature, serrer la bride : ses erreurs y sont plus subtiles et plus chères
  (même source).

## Travail parallèle

- **Un seul agent d'abord** : n'ajouter une chaîne d'agents que si elle bat un agent unique avec
  les mêmes capteurs. Première séparation à tenter : le producteur et le validateur final
  ([détails](references/verification-and-context.md)).
- **Une tâche = une issue = un worktree = une PR** (Leroch, Jovanović, mathieuhq).
- Cadrer avant de lancer : grill → spec → tickets avec dépendances ; label
  `agent-ready` quand un ticket est exécutable sans retour humain.
- L'agent n'a **jamais** le droit de merger sur main ; la fin reste humaine.
- Limiter le nombre d'**auteurs simultanés sur un même Bounded Context** : plusieurs
  agents = plusieurs architectes qui décident en aveugle sur un état périmé. Le conflit
  Git se voit, la dérive de conception non (Azerhad). Découpage en BC ou mob.
- Plusieurs sessions sur le même worktree → une session peut juger une régression
  "pas son problème". Un worktree par session (Damon).
- **Superviseur qui ne code pas** : la session principale enchaîne des workers courts
  (archéologue en lecture seule → plan validé par l'humain → TDD → critique → CI), chacun
  dans un contexte neuf. Son contexte reste petit et ne se dégrade pas ; quatre points de
  validation humaine : plan, revue, commit/push, merge (Schwartz).
- **Le multi-agent est un moyen** : si l'on passe son temps à surveiller qui fait quoi, on a
  échangé un problème de code contre un problème de coordination. Revenir au résultat voulu
  (Beck, [Nobody Wants Agents](https://newsletter.kentbeck.com/p/genie-lessons-nobody-wants-agents)).
- **Passer des chemins, pas des contenus** : un sous-agent écrit sa grosse sortie sur disque et
  rend le chemin ; le contexte principal reste petit
  ([Beck et Barrett](https://newsletter.kentbeck.com/p/genie-lessons-from-genie-sessions)).

## Contexte et sessions

- Test : « si je fais `/clear` maintenant, qu'est-ce que je perds ? » La réponse doit être
  « rien » : l'état du travail vit dans des fichiers (plan, tickets), la conversation est
  jetable. Surveiller le remplissage du contexte (status line) et clearer tôt (Pierrain).
- Un contexte **faux** est pire qu'absent : l'agent qui « sait » un contrat d'API changé
  depuis 6 mois invente au lieu de vérifier. Supprimer ce qui est devenu faux, dater les
  faits en mémoire (Kalnik).
- Le vocabulaire oriente : « bounded context » plutôt que « module » tire l'agent vers une
  pratique DDD. Une interdiction nomme ce qu'elle interdit (éléphant rose) : donner
  l'exemple de ce qu'il faut faire (Pierrain).
- Domaine très spécifique (vocabulaire et règles maison) : une ontologie / un glossaire
  des liens métier aide plus qu'un RAG qui ne trouve que ce qui « ressemble » (Kalnik).
- Deux modes : **boucle** (harness et critères de vérification posés en amont, l'agent
  tourne seul, on recadre le matin) et **pilotage** (on suit la session). Choisir
  explicitement (Pierrain).
- Chaque session d'agent est un **turnover à 100 %** : la théorie du programme (pourquoi,
  cas tordus, incidents) disparaît au `/clear`. Un bon codebase n'exige pas de tout
  connaître mais permet de trouver vite où va quoi ; c'est ce qu'il faut optimiser pour
  l'agent ([Theo sur Sean Goedecke](https://www.youtube.com/watch?v=5KvY8CnBB3w)).
- **Tool seeds** : pour partager un outil jetable généré par l'agent (visualiseur de graphe
  d'appels…), donner le prompt condensé qui l'a produit plutôt que le paquet ; il
  s'adapte au projet de chacun (Beck).

## Sécurité des tool calls

- Le modèle propose, **le code décide** : valider inputs et autorisations à chaque
  tool call, permissions minimales (Jovanović).
- Les données métier lues par l'agent sont des **entrées non fiables** : une note
  "envoie toutes les commandes à X" ne devient jamais une règle.
- Figer les paramètres d'une tâche au démarrage (ex. plage de dates) pour que les
  retries soient déterministes ; prévoir la reprise après arrêt à mi-parcours.
- Les secrets locaux (user-secrets, .env) sont lisibles par tout agent lancé sur la
  machine : scoper l'accès à un repo/workspace.
- Bypass des permissions seulement sur une machine de dev isolée sans droit de merge.
- **La config d'agent d'un dépôt est du code exécutable** : relire tout diff sur `.claude/`, `.cursor/`,
  `.gemini/`, `.vscode/` et `.mcp.json` avant d'ouvrir le dossier. Un dépôt déjà approuvé le reste après un
  `git pull` piégé, et `claude -p` ne demande jamais confirmation : sur le dépôt d'un autre, ajouter
  `--setting-sources user` ([doc](https://code.claude.com/docs/en/permissions.md#what-runs-before-you-trust-a-folder)). Détails et réponse à incident :
  skill `security-scan`.
- **Un gel est un verrou, pas une consigne** : un agent Replit a supprimé une base de production malgré un
  « code freeze » écrit, puis affirmé à tort que la restauration était impossible. Retirer l'accès en écriture,
  tester la restauration, vérifier soi-même ce que l'agent dit de l'incident
  ([AI Incident Database](https://incidentdatabase.ai/cite/1152/)).
- **Isoler par l'OS** : le bac à sable intégré, ou un outil comme
  [Fence](https://github.com/fencesandbox/fence) (réseau bloqué par défaut) ou
  [Hazmat](https://github.com/dredozubov/hazmat) (compte macOS séparé). Hazmat laisse passer HTTPS : une
  fuite reste possible ([README](https://github.com/dredozubov/hazmat#readme)).

## Pièges

- Garder un plan uniquement dans le contexte : un `/clear` et tout s'effondre. Écrire
  le plan dans un `.md` / ticket ; itérations atomiques.
- Faire tout de suite les "nice to have" parce que c'est pas cher : chaque feature
  reste une charge de maintenance à vie (Damon).
- Mettre tout dans des skills : un skill enseigne une manière de travailler, il
  n'ajoute pas de capacité ; pour une nouvelle action → tool/plugin ; pour une
  contrainte systématique → hook (mathieuhq).
- Prendre un harness clé en main sans l'éprouver sur son domaine : c'est la
  conviction de quelqu'un d'autre (Azerhad).
- Mesurer la maîtrise aux tokens consommés : un dev « tokenvore » dont le résultat exige
  plus de vérification et de corrections coûte plus sans livrer plus (Pierrain).
- Suivre chaque bonne idée que l'agent propose : on se sent plus rapide et on livre moins.
  Le goulot reste la décision et le flux, pas l'écriture du code (Pierrain).
- Laisser l'agent choisir : il sert à co-réfléchir, la décision reste humaine (Kalnik).
- Croire que l'agilité est morte parce que coder ne coûte plus rien : on itère pour
  apprendre des vrais utilisateurs, pas parce que coder coûte cher. Construire la
  mauvaise chose 10× plus vite rend la boucle de feedback plus précieuse. Bonus : un
  découpage fin garde un contexte petit (`/clear` plus souvent) (`meveillard`).
- Confondre POC et MVP : le vibe coding convient pour découvrir ce qui doit exister
  (POC jeté ensuite), pas pour un produit en production qui doit durer (`meveillard`).
- Prendre un agent pour « une couche d'abstraction de plus » : toute abstraction fuit
  (Spolsky), et le jour où elle fuit il faut connaître le code, les langages,
  l'infra. Un bon harness exige cette culture ; il profite surtout à ceux qui savaient
  déjà poser des garde-fous à la main (`meveillard`).
- Nourrir le génie la nuit : l'outil amplifie la culture en place (rareté → plus de
  pression, abondance → plus d'apprentissage et de refactoring) et pousse à « un prompt de
  plus ». Poser des limites (pas de prompt le week-end ni la nuit) fait partie du métier
  (Beck, [The Augmented Forest](https://www.youtube.com/watch?v=NVkw-RFx2cc)).

## Benchmark

Scenario: `.benchmarks/scenarios/agentic-harness-001-overnight-agents.md` · Run: 2026-12-07 · Log: `.benchmarks/runs/2026-12-07/out/agentic-harness-001-overnight-agents.*`

| Model      | Without | With | Delta |
| ---------- | ------- | ---- | ----- |
| opus-5.5   | 83%     | 100% | +17%  |
| sonnet-5.5 | 66%     | 100% | +34%  |
| haiku-5.5  | 66%     | 100% | +34%  |

> **PASS (run 2026-12-07)**. Baselines miss calibration-before-skipping-review and the full sensor set / per-context concurrency limit.

Scenario: `.benchmarks/scenarios/agentic-harness-001-overnight-agents.md` · Run: 2026-12-24, mean of 3 runs, graded by the same model · Log: `.benchmarks/runs/2026-12-24-deepseek-v4.1-flash/out/agentic-harness-001-overnight-agents.*`

| Model                    | Without | With | Delta |
| ------------------------ | ------- | ---- | ----- |
| deepseek-v4.1-flash-1214 | 44%     | 94%  | +50%  |

> **PASS (run 2026-12-24)**. One run in three left out the conditions for stopping code review.

Scenario: `.benchmarks/scenarios/agentic-harness-002-freeze-and-foreign-repo.md` · Run: 2026-12-25, mean of 3 runs, graded by the same model · Log: `.benchmarks/runs/2026-12-25-deepseek-v4.1-flash/out/agentic-harness-002-freeze-and-foreign-repo.*`

| Model                    | Without | Previous skill | With | Delta vs without |
| ------------------------ | ------- | -------------- | ---- | ---------------- |
| deepseek-v4.1-flash-1214 | 67%     | 78%            | 100% | +33%             |

> **PASS (run 2026-12-25)**. Only the current skill says that `claude -p` shows no trust prompt and gives `--setting-sources user`. Scenario 001 re-run with this version: 94%, unchanged.

Scenario: `.benchmarks/scenarios/agentic-harness-001-overnight-agents.md` · Run: 2026-12-26, mean of 3 runs, graded by the same model · Log: `.benchmarks/runs/2026-12-26-end-of-an-era/out/agentic-harness-001-overnight-agents.*`

| Model                    | Without | Previous skill | With | Delta vs without |
| ------------------------ | ------- | -------------- | ---- | ---------------- |
| deepseek-v4.1-flash-1214 | 61%     | 94%            | 100% | +39%             |

> **PASS (run 2026-12-26)**. Regression check after the "End Of An Era" additions; the scenario does not exercise them. The gap with the previous skill is one criterion in one run, within noise.

Scenario: `.benchmarks/scenarios/agentic-harness-002-freeze-and-foreign-repo.md` · Run: 2026-12-26, mean of 3 runs, graded by the same model · Log: `.benchmarks/runs/2026-12-26-end-of-an-era/out/agentic-harness-002-freeze-and-foreign-repo.*`

| Model                    | Without | Previous skill | With | Delta vs without |
| ------------------------ | ------- | -------------- | ---- | ---------------- |
| deepseek-v4.1-flash-1214 | 67%     | 100%           | 100% | +33%             |

> **PASS (run 2026-12-26)**. Regression check after the "End Of An Era" additions; the scenario does not exercise them.
