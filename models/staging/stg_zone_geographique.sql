select code_commune_postal, lb_commune, code_postal, code_departement, lb_departement, code_region, lb_region
from {{ ref('_stg_zone_geographique_deduplicated') }}
where rn = 1
    and code_commune_postal is not null
    and code_postal is not null
    and code_departement is not null
    and lb_departement is not null
    and code_region is not null
    and lb_region is not null
