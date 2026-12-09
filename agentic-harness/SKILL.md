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
Anthony Cyrille, Antoine Coulon, Bruno Boucard, Nicolas Martignole, Johan Leroch, Kent Beck.

## Principe central

Un agent qui ne peut pas vérifier son propre travail crée du travail pour vous.
Le harness = **guides** (feedforward : règles, skills, types, DSL) + **capteurs**
(feedback : tests, typecheck, lint, règles d'archi, CI). Une codebase propre est la
_cible_, pas le harness : elle montre des exemples mais ne dit pas ce qui est
intentionnel, toléré ou interdit (Kahlaoui).

## Checklist d'un harness

1. **Règles d'architecture exécutables** : le domaine ne dépend de rien, la persistance
   seulement dans les adapters secondaires, pas de dépendance directe entre Bounded
   Contexts. Tests d'architecture en CI (ArchUnit, NetArchTest, dependency-cruiser…).
2. **Règles de dev vérifiables** : primitives wrappées, pas de flottants pour l'argent,
   mocks uniquement sur "notre" code (Damon).
3. **Boucle de validation documentée** que l'agent lance seul à chaque itération :
   build + tests + lint. Elle doit coûter du compute, pas des tokens.
4. **Signal indépendant** avant d'accepter un patch : analyse statique/sécurité,
   test qui échoue sur l'ancien code et passe sur le fix (Jovanović).
5. **AGENTS.md minimal** : seulement ce que le modèle ne peut pas deviner en lisant le
   code. Instructions stables (le cache casse si le préambule bouge) (Boucard).

## Relire ou ne pas relire le code ?

- **Phase 1 – calibrage** : relire beaucoup, pour repérer les biais de l'agent et
  ajuster prompts, skills, hooks. C'est un investissement (Azerhad, Damon).
- **Phase 2 – vue hélicoptère** : relire workflow, direction, décisions de conception.
  Ouvrir des fichiers au hasard, renommer, introduire des objets (Cyrille).
- Ne pas relire ligne à ligne n'est acceptable que si : le **risque** est acceptable,
  l'agent est **contraint** (tests unitaires, intégration, archi, Gherkin) et la
  sortie est **vérifiée** (QA, mutation testing) (Jovanović sur Uncle Bob).
- Revenir en phase 1 dès qu'on change un élément d'architecture.

## Travail parallèle

- **Une tâche = une issue = un worktree = une PR** (Leroch, Jovanović, mathieuhq).
- Cadrer avant de lancer : grill → spec → tickets avec dépendances ; label
  `agent-ready` quand un ticket est exécutable sans retour humain.
- L'agent n'a **jamais** le droit de merger sur main ; la fin reste humaine.
- Limiter le nombre d'**auteurs simultanés sur un même Bounded Context** : plusieurs
  agents = plusieurs architectes qui décident en aveugle sur un état périmé. Le conflit
  Git se voit, la dérive de conception non (Azerhad). Découpage en BC ou mob.
- Plusieurs sessions sur le même worktree → une session peut juger une régression
  "pas son problème". Un worktree par session (Damon).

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

## Benchmark

Scenario: `.benchmarks/scenarios/agentic-harness-001-overnight-agents.md` · Run: 2026-12-07 · Log: `.benchmarks/runs/2026-12-07/out/agentic-harness-001-overnight-agents.*`

| Model      | Without | With | Delta |
| ---------- | ------- | ---- | ----- |
| opus-5.5   | 83%     | 100% | +17%  |
| sonnet-5.5 | 66%     | 100% | +34%  |
| haiku-5.5  | 66%     | 100% | +34%  |

> **PASS (run 2026-12-07)**. Baselines miss calibration-before-skipping-review and the full sensor set / per-context concurrency limit.
