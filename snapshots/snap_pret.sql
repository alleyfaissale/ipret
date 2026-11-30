{% snapshot snap_pret %}
{{
    config(
        target_schema='silver',
        unique_key='id_pret',
        strategy='check',
        check_cols=['cd_statut_pret', 'mt_pret', 'nb_duree_remboursement', 'tx_interet_pret', 'cd_periodicite_remboursement']
    )
}}
-- Historise le prêt : un changement de statut (En cours -> Soldé / Impayé)
-- crée une nouvelle version et ferme l'ancienne (dbt_valid_to renseigné).
with pret as (
    {{ select_pret_cleaned() }}
)
select id_pret, dt_pret, mt_pret, nb_duree_remboursement, tx_interet_pret,
       cd_type_pret, id_emprunteur, cd_statut_pret, cd_periodicite_remboursement
from pret
where {{ pret_is_valid() }}
{% endsnapshot %}
