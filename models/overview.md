{% docs __overview__ %}
# Projet ipret : suivi des prêts

Pipeline **Snowflake - Talend - dbt** du TP EDD (ISTIC, Master 2 MIAGE).

1. **Bronze** : 9 fichiers CSV récupérés depuis Google Drive et chargés tels quels par Talend (`jMasterBronze`).
2. **Staging** : nettoyage (espaces, codes, 5 formats de date, montants avec espace / virgule / €, valeurs manquantes N/A, NULL, -),
   dédoublonnage (`_stg_*_deduplicated`), lignes valides (`stg_*`) et rejets historisés (`stg_*_rejected`, incrémental).
3. **Snapshots** : historisation SCD type 2 des emprunteurs (`snap_emprunteur`) et des prêts (`snap_pret`).
4. **Silver** : modèle en flocon (dimensions, sous-dimensions géographiques issues du seed `file_zone_geographique`,
   faits `fact_pret` et `fact_remboursement` avec leurs rejets).
5. **Gold** : modèle en étoile exposé à Power BI.

Tests : tests génériques (unique, not_null, relationships, accepted_values, dbt_utils.accepted_range),
tests singuliers (dossier `tests/`) et tests unitaires (`models/staging/unit_tests.yml`).
{% enddocs %}
