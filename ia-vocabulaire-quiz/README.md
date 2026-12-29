# IA Vocabulaire - Quiz Mobile

Quiz de 30 concepts sur le vocabulaire de l'Intelligence Artificielle en français.

Application mobile construite avec [ClojureDart](https://github.com/Tensegritics/ClojureDart) pour Flutter.

## Structure

```
src/quiz/
  core.cljd        — Point d'entrée, thème Material, routage
  data.cljd        — Les 30 questions réparties en 5 niveaux
  state.cljd       — Atome global, sélecteurs, actions
  screens/
    home.cljd      — Écran d'accueil, sélection de niveau
    quiz.cljd      — Quiz avec correction immédiate et explications
    results.cljd   — Score final, message d'encouragement
    review.cljd    — Revue des erreurs avec bonnes réponses
  widgets/         — (réservé pour widgets réutilisables)
test/quiz/
  core_test.cljd   — Tests unitaires (structures, état, logique)
```

## Niveaux

| Niveau | Nom         | Questions | Description                                  |
|--------|-------------|-----------|----------------------------------------------|
| 1      | Débutant    | 8         | Concepts fondamentaux de l'IA                |
| 2      | Intermédiaire | 4       | Réseaux de neurones et Deep Learning         |
| 3      | Avancé      | 9         | Optimisation et techniques d'entraînement    |
| 4      | Expert      | 6         | LLMs, Transformers et fine-tuning            |
| 5      | Maître      | 3         | Techniques avancées de pointe                |

## Fonctionnalités

- 30 questions à choix multiples (4 choix par question)
- Correction immédiate avec explication détaillée
- Score et pourcentage en temps réel
- Barre de progression
- Filtre par niveau (optionnel)
- Mélange aléatoire des questions
- Revue des erreurs après le quiz
- Interface responsive adaptée au mobile
- Thème Material 3 en français

## Prérequis

- Clojure CLI >= 1.12
- Java JDK >= 21
- Flutter SDK >= 3.50
- Dart SDK >= 3.14

## Démarrage rapide

```sh
# 1. Initialiser le projet Flutter (génère android/, ios/, lib/main.dart)
clj -M:cljd init

# 2. Compiler ClojureDart → Dart
clj -M:cljd compile

# 3. Lancer sur un appareil connecté
clj -M:cljd flutter

# 4. Tests
clj -M:test:cljd test
```

## Tests unitaires

```sh
clj -M:test:cljd test
```

Les tests couvrent :
- Structure des données (30 questions, 5 niveaux, IDs uniques)
- Initialisation et filtrage par niveau
- Flux de réponse (correct/incorrect, score)
- Progression et pourcentage
- Revue des erreurs
- Réinitialisation (recommencer)

## Déploiement

L'application cible Flutter 3.50 et utilise ClojureDart au SHA `8f9787e48f0559e61951f17e87e265072de30ce5`.

Pour mettre à jour ClojureDart :
```sh
clj -M:cljd upgrade
```