# ipret : TP EDD (Snowflake - Talend - dbt)

Projet dbt du suivi des prêts. Bronze chargée par Talend (`jMasterBronze`), puis staging, snapshots, silver (flocon) et gold (étoile).

## Lancer
```
source /Users/alley/DEV_DBT/SALE_MANAGEMENT/dbt-env/bin/activate
dbt deps
dbt seed       # charge le fichier interne file_zone_geographique
dbt snapshot   # historisation SCD2 (emprunteurs, prêts)
dbt run        # staging, silver, gold
dbt test       # tests génériques, singuliers et unitaires
dbt docs generate && dbt docs serve
```
Orchestration : `scripts/run_dbt.sh` (dbt deps + dbt build, sortie dans logs/run_dbt.log).
