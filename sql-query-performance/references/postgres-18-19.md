# PostgreSQL 18 et 19 : ce qui change en revue

Point de départ : deux vidéos d'awesome-coding ([18](https://www.youtube.com/watch?v=yIaE9lONIVI), [19](https://www.youtube.com/watch?v=3Ep8athbXRs)). Faits vérifiés dans les notes de version [18](https://www.postgresql.org/docs/18/release-18.html) et [19](https://www.postgresql.org/docs/19/release-19.html). Vérifier `SHOW server_version` avant de proposer quoi que ce soit.

## PostgreSQL 18

| Besoin                          | Avant                            | Maintenant                                                                                     |
| ------------------------------- | -------------------------------- | ---------------------------------------------------------------------------------------------- |
| Clé triable                     | Extension ou code applicatif     | `uuidv7()` natif                                                                               |
| Empêcher deux réservations      | Trigger, ou contrainte `EXCLUDE` | `UNIQUE (room_id, during WITHOUT OVERLAPS)` ; index GiST, donc `btree_gist` pour `room_id`     |
| Audit d'un `UPDATE`             | Relire avant d'écrire            | `RETURNING old.price, new.price`                                                               |
| Colonne calculée                | `STORED`, coût en écriture       | Virtuelle par défaut, calculée à la lecture ; écrire `STORED` si elle doit être indexée        |
| Filtre sans la première colonne | Index dédié                      | _Skip scan_ possible si la première colonne a peu de valeurs distinctes ; le confirmer au plan |

- Les E/S asynchrones accélèrent les **lectures** (parcours séquentiels, _bitmap heap scans_, `VACUUM`). Le gain « 2 à 3 fois » annoncé dépend du stockage : mesurer.
- `pg_upgrade` conserve les statistiques de l'optimiseur, sauf les statistiques étendues : relancer `ANALYZE` pour celles-ci.

## PostgreSQL 19

### Créer ou récupérer, sans course

```sql
INSERT INTO tags (name) VALUES ($1)
ON CONFLICT (name) DO SELECT
RETURNING id;
```

Remplace `SELECT` puis `INSERT` (course) et le faux `DO UPDATE SET name = excluded.name`, qui écrit une nouvelle version de ligne pour rien. `RETURNING` est obligatoire. Avec `DO NOTHING`, la ligne existante n'est pas renvoyée.

### Relire sa propre écriture sur un réplica

1. Sur le primaire, **après le commit** : `SELECT pg_current_wal_insert_lsn();`
2. Sur le réplica, **hors transaction ou en première instruction** : `WAIT FOR LSN '0/306EE20' WITH (TIMEOUT '500ms', NO_THROW);`
3. Lire le statut : `success` → lire ici ; `timeout` ou `not in recovery` → lire sur le primaire.

Sans `TIMEOUT`, l'attente est illimitée. À réserver aux lectures qui suivent une écriture du même utilisateur.

### Rendre l'espace disque

`REPACK` remplace `VACUUM FULL` et `CLUSTER`. `REPACK (CONCURRENTLY) orders;` laisse lire et écrire, sauf un court verrou exclusif à la fin. Avant de le lancer :

- espace libre au moins égal à la table **plus** ses index ;
- clé primaire ou identité de réplica par index ; ni table partitionnée, ni `UNLOGGED`, ni bloc de transaction ;
- **pas de longue transaction en cours** : un instantané pris avant l'opération peut voir la table **vide**, sans erreur. Un rapport en `REPEATABLE READ` peut donc être faux.

### Figer un plan

`pg_plan_advice` décrit un plan (`EXPLAIN (PLAN_ADVICE)`) et peut l'imposer. Dernier recours, après `EXPLAIN ANALYZE`, statistiques à jour et index : un plan figé ne suit plus l'évolution des données.
