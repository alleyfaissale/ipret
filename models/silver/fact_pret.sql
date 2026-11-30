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
select id_pret,
       id_dim_calendar, id_dim_emprunteur, id_dim_type_pret, id_dim_statut_pret, id_dim_periodicite_remboursement,
       mt_pret,
       nb_duree_remboursement,
       tx_interet_pret,
       1 as nb_pret
from join_dim
where id_dim_calendar is not null
  and id_dim_emprunteur is not null
  and id_dim_type_pret is not null
  and id_dim_statut_pret is not null
  and id_dim_periodicite_remboursement is not null
