{% snapshot snap_emprunteur %}
{{
    config(
        target_schema='silver',
        unique_key='id_emprunteur',
        strategy='check',
        check_cols=['lb_civilite', 'lb_nom', 'lb_prenom', 'lb_email', 'cd_postal', 'cd_type_emprunteur', 'cd_statut_emprunteur']
    )
}}
-- Lecture directe de la zone bronze (macro de nettoyage partagée avec la staging),
-- pour que "dbt snapshot" fonctionne avant "dbt run".
with emprunteur as (
    {{ select_emprunteur_cleaned() }}
)
select id_emprunteur, lb_civilite, lb_nom, lb_prenom, dt_naissance, lb_email,
       cd_postal, cd_type_emprunteur, cd_statut_emprunteur
from emprunteur
where {{ emprunteur_is_valid() }}
{% endsnapshot %}
