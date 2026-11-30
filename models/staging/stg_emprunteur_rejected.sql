{{
    config(
        materialized='incremental',
        unique_key='rejection_id'
    )
}}

select
       {{ dbt_utils.generate_surrogate_key(['id_emprunteur', 'lb_nom', 'lb_prenom', 'dt_naissance', 'cd_type_emprunteur', 'cd_statut_emprunteur', 'rn']) }} as rejection_id,
       id_emprunteur, lb_civilite, lb_nom, lb_prenom, dt_naissance, lb_email,
       cd_postal, cd_type_emprunteur, cd_statut_emprunteur,
       convert_timezone('Europe/Paris', current_timestamp()) as rejected_at,
       case
            when id_emprunteur is null then 'missing emprunteur id'
            when lb_nom is null then 'missing last name'
            when lb_prenom is null then 'missing first name'
            when dt_naissance is null then 'invalid birth date'
            when cd_type_emprunteur is null then 'missing type emprunteur code'
            when cd_statut_emprunteur is null then 'missing statut emprunteur code'
            when rn > 1 then 'deduplicate key'
        end as rejected_reason
from {{ ref('_stg_emprunteur_deduplicated') }}
where not coalesce(({{ emprunteur_is_valid() }}), false)
