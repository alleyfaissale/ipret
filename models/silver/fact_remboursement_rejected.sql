with join_dim as (
    select r.id_remboursement, r.dt_remboursement, r.id_pret, r.cd_mode_remboursement,
           ca.id_dim_calendar, fp.id_dim_emprunteur, mr.id_dim_mode_remboursement,
           r.mt_rembourse, r.mt_capital_paye, r.mt_interet_paye
    from {{ ref('stg_remboursement') }} r
        left outer join {{ ref('dim_calendar') }} ca
            on r.dt_remboursement = ca.dt_calendar
        left outer join {{ ref('fact_pret') }} fp
            on r.id_pret = fp.id_pret
        left outer join {{ ref('dim_mode_remboursement') }} mr
            on r.cd_mode_remboursement = mr.cd_mode_remboursement
)
select id_remboursement, dt_remboursement, id_pret, cd_mode_remboursement,
       convert_timezone('Europe/Paris', current_timestamp()) as rejected_at,
       case
           when id_dim_calendar is null then 'missing calendar date'
           when id_dim_emprunteur is null then 'missing pret'
           when id_dim_mode_remboursement is null then 'missing mode remboursement'
       end as rejected_reason
from join_dim
where id_dim_calendar is null
   or id_dim_emprunteur is null
   or id_dim_mode_remboursement is null
