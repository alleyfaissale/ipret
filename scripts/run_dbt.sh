#!/usr/bin/env bash

# Se placer à la racine du projet (dossier parent de scripts/) | Move to the project root (parent folder of scripts/)
cd "$(dirname "$0")/.." || exit 1

# Créer le dossier de logs s'il n'existe pas | Create the logs folder if it does not exist
mkdir -p logs

# Activer l'environnement Python de dbt | Activate the dbt Python environment
source /Users/alley/DEV_DBT/SALE_MANAGEMENT/dbt-env/bin/activate

# Installer les packages dbt listés dans packages.yml | Install the dbt packages listed in packages.yml
dbt deps

# Exécuter les modèles, tests, seeds et snapshots dans l'ordre des dépendances, | Run models, tests, seeds and snapshots in dependency order,
# et ajouter toute la sortie (stdout et stderr) au fichier de log | and append all output (stdout and stderr) to the log file
dbt build >> logs/run_dbt.log 2>&1
