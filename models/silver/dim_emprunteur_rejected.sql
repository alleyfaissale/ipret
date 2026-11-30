select
    se.id_emprunteur,
    se.lb_nom,
    se.lb_prenom,
    se.cd_postal,
    se.cd_type_emprunteur,
    se.cd_statut_emprunteur,
    convert_timezone('Europe/Paris', current_timestamp()) as rejected_at,
    case
        when te.cd_type_emprunteur is null then 'unknown type emprunteur'
        when st.cd_statut_emprunteur is null then 'unknown statut emprunteur'
        when cp.cd_postal is null then 'unknown postal code'
    end as rejected_reason
from {{ ref('snap_emprunteur') }} se
    left outer join {{ ref('dim_code_postal') }} cp on se.cd_postal = cp.cd_postal
    left outer join {{ ref('dim_type_emprunteur') }} te on se.cd_type_emprunteur = te.cd_type_emprunteur
    left outer join {{ ref('dim_statut_emprunteur') }} st on se.cd_statut_emprunteur = st.cd_statut_emprunteur
where te.cd_type_emprunteur is null
   or st.cd_statut_emprunteur is null
   or (se.cd_postal is not null and cp.cd_postal is null)
