{{ config(alias='fact_remboursement') }}

select  id_remboursement,
        id_pret,
        id_dim_calendar,
        id_dim_emprunteur,
        id_dim_mode_remboursement,
        id_dim_type_pret,
        id_dim_statut_pret,
        id_dim_periodicite_remboursement,
        mt_rembourse,
        mt_capital_paye,
        mt_interet_paye,
        nb_remboursement
from {{ ref('fact_remboursement') }}
