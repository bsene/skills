#!/bin/bash
# Script de migration : copie les sources ClojureDart du quiz IA Vocabulaire
# depuis le répertoire skills vers le projet cible.
#
# Usage : bash migrate-to-target.sh TARGET_DIR [SOURCE_DIR]
#
# Prérequis :
#   - Le projet cible doit exister
#   - Java JDK >= 21, Clojure CLI >= 1.12, Flutter SDK >= 3.50

set -euo pipefail

if [[ $# -lt 1 || $# -gt 2 ]]; then
  echo "Usage : bash migrate-to-target.sh TARGET_DIR [SOURCE_DIR]" >&2
  exit 2
fi

TARGET_DIR="$1"
SOURCE_DIR="${2:-$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)}"

echo "=== Migration du quiz IA Vocabulaire vers le projet cible ==="
echo "Source : $SOURCE_DIR"
echo "Cible  : $TARGET_DIR"
echo ""

# Étape 1 : Copier les sources ClojureDart
echo "1. Copie des sources src/ et test/..."
rsync -av --delete "$SOURCE_DIR/src/" "$TARGET_DIR/src/"
rsync -av --delete "$SOURCE_DIR/test/" "$TARGET_DIR/test/"

# Étape 2 : Copier les fichiers de configuration
echo "2. Copie des fichiers de configuration..."
cp "$SOURCE_DIR/deps.edn" "$TARGET_DIR/deps.edn"
cp "$SOURCE_DIR/pubspec.yaml" "$TARGET_DIR/pubspec.yaml"
cp "$SOURCE_DIR/analysis_options.yaml" "$TARGET_DIR/analysis_options.yaml"
cp "$SOURCE_DIR/.gitignore" "$TARGET_DIR/.gitignore"
cp "$SOURCE_DIR/README.md" "$TARGET_DIR/README.md"

# Étape 3 : Initialiser le projet Flutter (génère android/, ios/, lib/main.dart, etc.)
echo "3. Initialisation Flutter + ClojureDart..."
cd "$TARGET_DIR"
clj -M:cljd init

# Étape 4 : Compiler
echo "4. Compilation ClojureDart -> Dart..."
clj -M:cljd compile

# Étape 5 : Analyser
echo "5. Analyse Flutter..."
flutter analyze

# Étape 6 : Tests
echo "6. Lancement des tests..."
clj -M:test:cljd test

echo ""
echo "=== Migration terminée avec succès ==="
echo "Pour lancer l'application : cd $TARGET_DIR && clj -M:cljd flutter"
