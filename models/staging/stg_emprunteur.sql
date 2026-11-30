select id_emprunteur, lb_civilite, lb_nom, lb_prenom, dt_naissance, lb_email,
       cd_postal, cd_type_emprunteur, cd_statut_emprunteur
from {{ ref('_stg_emprunteur_deduplicated') }}
where {{ emprunteur_is_valid() }}
