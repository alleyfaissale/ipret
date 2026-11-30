-- Un remboursement ne peut pas avoir lieu avant la date du prêt.
select r.id_remboursement, r.id_dim_calendar as dt_remboursement, p.id_dim_calendar as dt_pret
from {{ ref('fact_remboursement') }} r
    inner join {{ ref('fact_pret') }} p on r.id_pret = p.id_pret
where r.id_dim_calendar < p.id_dim_calendar
