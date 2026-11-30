{{ config(alias='dim_emprunteur') }}
with zone_geographique as
(
select
    cp.id_dim_code_postal,
    cp.cd_postal,
    d.cd_departement,
    d.lb_departement,
    r.cd_region,
    r.lb_region
from {{ ref('dim_code_postal') }} cp
    inner join {{ ref('dim_departement') }} d
        on cp.id_dim_departement = d.id_dim_departement
    inner join {{ ref('dim_region') }} r
        on d.id_dim_region = r.id_dim_region
)
select
    e.id_dim_emprunteur,
    e.valid_from,
    e.valid_to,
    e.is_current_version,
    e.id_emprunteur,
    e.lb_civilite,
    e.lb_nom,
    e.lb_prenom,
    e.dt_naissance,
    datediff(year, e.dt_naissance, current_date()) as nb_age,
    coalesce(e.lb_email, 'Non renseigné') as lb_email,
    te.cd_type_emprunteur,
    te.lb_type_emprunteur,
    st.cd_statut_emprunteur,
    st.lb_statut_emprunteur,
    coalesce(zg.cd_postal, 'Non renseigné') as cd_postal,
    coalesce(zg.cd_departement, 'NR') as cd_departement,
    coalesce(zg.lb_departement, 'Non renseigné') as lb_departement,
    coalesce(zg.cd_region, 'NR') as cd_region,
    coalesce(zg.lb_region, 'Non renseigné') as lb_region
from {{ ref('dim_emprunteur') }} e
    inner join {{ ref('dim_type_emprunteur') }} te
        on e.id_dim_type_emprunteur = te.id_dim_type_emprunteur
    inner join {{ ref('dim_statut_emprunteur') }} st
        on e.id_dim_statut_emprunteur = st.id_dim_statut_emprunteur
    left outer join zone_geographique zg
        on e.id_dim_code_postal = zg.id_dim_code_postal
