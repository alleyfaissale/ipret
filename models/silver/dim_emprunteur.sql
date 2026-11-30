-- Dimension emprunteur historisée (SCD type 2) construite sur le snapshot snap_emprunteur.
-- Valeurs manquantes : civilité absente -> 'Non renseigné' ; code postal absent -> pas de rattachement géographique.
select
    row_number() over (order by se.dbt_scd_id) as id_dim_emprunteur,
    se.dbt_valid_from as valid_from,
    se.dbt_valid_to as valid_to,
    case when se.dbt_valid_to is null then 1 else 0 end as is_current_version,
    se.id_emprunteur,
    coalesce(se.lb_civilite, 'Non renseigné') as lb_civilite,
    se.lb_nom,
    se.lb_prenom,
    se.dt_naissance,
    se.lb_email,
    cp.id_dim_code_postal,
    te.id_dim_type_emprunteur,
    st.id_dim_statut_emprunteur
from {{ ref('snap_emprunteur') }} se
    left outer join {{ ref('dim_code_postal') }} cp on se.cd_postal = cp.cd_postal
    left outer join {{ ref('dim_type_emprunteur') }} te on se.cd_type_emprunteur = te.cd_type_emprunteur
    left outer join {{ ref('dim_statut_emprunteur') }} st on se.cd_statut_emprunteur = st.cd_statut_emprunteur
where te.cd_type_emprunteur is not null
  and st.cd_statut_emprunteur is not null
  and (se.cd_postal is null or cp.cd_postal is not null)
