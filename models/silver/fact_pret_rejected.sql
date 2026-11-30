with pret as (
    -- version courante de chaque prêt (snapshot SCD2)
    select * from {{ ref('snap_pret') }}
    where dbt_valid_to is null
),
join_dim as (
    select p.id_pret, p.dt_pret, p.id_emprunteur,
           p.cd_type_pret, p.cd_statut_pret, p.cd_periodicite_remboursement,
           ca.id_dim_calendar, e.id_dim_emprunteur,
           tp.id_dim_type_pret, sp.id_dim_statut_pret, pr.id_dim_periodicite_remboursement,
           p.mt_pret, p.nb_duree_remboursement, p.tx_interet_pret
    from pret p
        left outer join {{ ref('dim_calendar') }} ca
            on p.dt_pret = ca.dt_calendar
        left outer join {{ ref('dim_emprunteur') }} e
            on p.id_emprunteur = e.id_emprunteur
            and e.is_current_version = 1
        left outer join {{ ref('dim_type_pret') }} tp
            on p.cd_type_pret = tp.cd_type_pret
        left outer join {{ ref('dim_statut_pret') }} sp
            on p.cd_statut_pret = sp.cd_statut_pret
        left outer join {{ ref('dim_periodicite_remboursement') }} pr
            on p.cd_periodicite_remboursement = pr.cd_periodicite_remboursement
)
select id_pret, dt_pret, id_emprunteur, cd_type_pret, cd_statut_pret, cd_periodicite_remboursement,
       convert_timezone('Europe/Paris', current_timestamp()) as rejected_at,
       case
           when id_dim_calendar is null then 'missing calendar date'
           when id_dim_emprunteur is null then 'missing emprunteur'
           when id_dim_type_pret is null then 'missing type pret'
           when id_dim_statut_pret is null then 'missing statut pret'
           when id_dim_periodicite_remboursement is null then 'missing periodicite'
       end as rejected_reason
from join_dim
where id_dim_calendar is null
   or id_dim_emprunteur is null
   or id_dim_type_pret is null
   or id_dim_statut_pret is null
   or id_dim_periodicite_remboursement is null
