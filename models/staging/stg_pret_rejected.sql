{{
    config(
        materialized='incremental',
        unique_key='rejection_id'
    )
}}

select
       {{ dbt_utils.generate_surrogate_key(['id_pret', 'dt_pret', 'mt_pret', 'id_emprunteur', 'rn']) }} as rejection_id,
       id_pret, dt_pret, mt_pret, nb_duree_remboursement, tx_interet_pret,
       cd_type_pret, id_emprunteur, cd_statut_pret, cd_periodicite_remboursement,
       convert_timezone('Europe/Paris', current_timestamp()) as rejected_at,
       case
            when id_pret is null then 'missing pret id'
            when dt_pret is null then 'invalid loan date'
            when mt_pret is null or mt_pret <= 0 then 'invalid loan amount'
            when nb_duree_remboursement is null or nb_duree_remboursement <= 0 then 'invalid duration'
            when tx_interet_pret is null then 'invalid interest rate'
            when cd_type_pret is null then 'missing type pret code'
            when id_emprunteur is null then 'missing emprunteur id'
            when cd_statut_pret is null then 'missing statut pret code'
            when cd_periodicite_remboursement is null then 'missing periodicite code'
            when rn > 1 then 'deduplicate key'
        end as rejected_reason
from {{ ref('_stg_pret_deduplicated') }}
where not coalesce(({{ pret_is_valid() }}), false)
