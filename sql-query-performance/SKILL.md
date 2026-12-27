---
name: sql-query-performance
description: >
  Revoir ou optimiser du code d'accès aux données (SQL, PostgreSQL, ORM : EF Core,
  JPA/Hibernate, Prisma) : N+1, index composites et couvrants, pagination par curseur,
  plans d'exécution, concurrence (write skew, verrous), tests d'intégration sur vraie
  base. Déclencheurs : "requête lente", "N+1", "index", "EXPLAIN", "pagination",
  "bulk insert", "Postgres 18/19", "VACUUM FULL", "read replica lag", "UUID vs ULID", "race condition en base", "in-memory database tests".
---

# SQL Query Performance

Synthèse de posts LinkedIn (2025-2026), surtout Milan Jovanović et Vlad Mihalcea, plus
Michael Azerhad (concurrence) et Raphaël Oester (ORM vs SQL).

## Les 5 questions de revue d'un accès aux données

1. **Combien d'allers-retours ?** Si le nombre de requêtes croît avec les données,
   c'est un N+1. Activer les logs SQL en dev et regarder une seule requête HTTP.
2. **Combien charge-t-on ?** Filtrer et projeter _avant_ `ToList()`/matérialisation ;
   ne ramener que les colonnes utiles.
3. **Peut-on utiliser un index ?** Une fonction sur une colonne bloque un index simple.
   Vérifier le plan, ne pas supposer.
4. **Que se passe-t-il quand la table grossit ?** Tester avec beaucoup de lignes et des
   distributions réalistes (un utilisateur à 10 000 lignes anciennes ≠ un actif).
5. **Où va l'entrée utilisateur ?** Paramètres pour les valeurs ; liste blanche pour les
   noms de colonnes. `FromSqlRaw` n'est sûr que si on trace l'input.

## Pièges ORM fréquents

- `.Where(...).ToList().Count > 0` → `Any()` (SQL `EXISTS`, s'arrête au premier).
  `.Count() > 0` compte tout ; `.ToList().Any()` a déjà tout chargé.
- Variable typée `IEnumerable<T>` : chaque `Any()`, `Count()`, `foreach` rejoue la
  requête. Garder `IQueryable`/`var`, ou matérialiser une fois si petit volume.
- `Sum()`/agrégat dans une boucle = N+1 : décrire tout le résultat en une requête.
- Split queries : une requête par collection ; mesurer, elles peuvent porter des JOIN
  inutiles.
- Bulk update/delete (`ExecuteUpdate`, etc.) hors unit of work → transaction explicite.
- Bulk insert : `COPY` (Postgres) / `SqlBulkCopy` (SQL Server) battent l'ORM.
- `findAll()` paraît innocent : savoir quel SQL l'ORM émet réellement (Mihalcea).
- Specification Pattern : rarement utile pour des règles fixes ; une méthode
  d'extension sur `IQueryable` suffit souvent.

## Index

- L'ordre des colonnes compte : `(user_id, created_at DESC)` pour "les 10 derniers d'un
  user", pas un index sur la date seule (qui peut rendre la requête 10× plus lente).
- "La requête utilise un index" n'est pas la fin de l'analyse : vérifier filtre, ordre
  de tri et nombre de boucles dans le plan.
- Index couvrant (`INCLUDE (status, total)`) → Index Only Scan, Heap Fetches: 0 ;
  à réserver aux lectures chaudes (coût en écriture et en taille).
- Lire `EXPLAIN (ANALYZE, BUFFERS)`, pas seulement le temps.
- Pagination par curseur sur index composite : comparer en **tuple**
  `(created_at, id) < ($1, $2)` pour que Postgres exploite l'index.
- Clés : UUID v4 aléatoires fragmentent les index ; préférer UUID v7/ULID (triables) —
  attention, triable = énumérable.

Nouveautés PostgreSQL 18 et 19 (`uuidv7()`, `WITHOUT OVERLAPS`, `ON CONFLICT DO SELECT`, `WAIT FOR LSN`, `REPACK`) et
leurs pièges : [references/postgres-18-19.md](references/postgres-18-19.md).

## Mythes

- "Filtrer avant de joindre" à la main : l'optimiseur le fait déjà ; même plan, SQL
  moins lisible. Écrire clair, puis mesurer. Aucun "truc" sans plan qui le prouve.
- Le cache ne sauve pas une requête lente : optimiser d'abord, cacher ensuite.
- Recherche plein texte qui grossit dans Postgres (LIKE → index FTS → tables + triggers)
  = moteur de recherche accidentel ; envisager un moteur dédié.
- Analytics sur la base OLTP : un dashboard peut ralentir le checkout ; séparer.

## Concurrence

- `if (!exists) save()` dans une transaction READ COMMITTED ne protège pas un invariant
  multi-lignes (**write skew**) : contrainte unique, verrou, ou isolation SERIALIZABLE.
- Décrément de stock concurrent sans jeton de concurrence → survente : update
  conditionnel (`WHERE seats_left > 0`) ou concurrency token.
- Un `lock` en mémoire ne protège pas une 2e instance : advisory lock Postgres (lié à
  la connexion ; enregistrer quand même les exécutions terminées et rendre idempotent).
- Isolation entre modules : un rôle Postgres par module avec droits sur son schéma ;
  le nom de schéma seul ne protège rien.

## Tests

- Base in-memory ≠ test d'intégration : elle ne détecte ni bugs SQL/LINQ, ni
  contraintes, ni migrations cassées. Vraie base via Testcontainers.
- Épingler les versions d'image, passer la connection string du conteneur, partager
  le conteneur tant que l'isolation tient.
- Si l'agent écrit le SQL brut sans ORM, l'exigence devient une couverture solide de
  tests d'intégration autour de l'adapter (Oester).

## Benchmark

Scenario: `.benchmarks/scenarios/sql-query-performance-001-recent-orders.md` · Run: 2026-12-07 · Log: `.benchmarks/runs/2026-12-07/out/sql-query-performance-001-recent-orders.*`

| Model      | Without | With | Delta |
| ---------- | ------- | ---- | ----- |
| opus-5.5   | 100%    | 100% | +0%   |
| sonnet-5.5 | 100%    | 100% | +0%   |
| haiku-5.5  | 83%     | 83%  | +0%   |

> **NEUTRAL (run 2026-12-07)**. High baseline, zero delta: models already know N+1, composite index, keyset pagination. Haiku misses the `(created_at, id)` tuple comparison with or without the skill. Next scenario should target the less-known content (write skew, advisory locks, in-memory DB tests).
