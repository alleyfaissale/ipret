with distinct_departement as (
    select distinct code_departement, lb_departement, code_region
    from {{ ref('stg_zone_geographique') }}
),
deduplicate_departement as (
    select code_departement, lb_departement, code_region,
           row_number() over (partition by code_departement order by lb_departement) as rn
    from distinct_departement
)
select  row_number() over (order by code_departement) as id_dim_departement,
        code_departement as cd_departement,
        lb_departement,
        r.id_dim_region
from deduplicate_departement d
    inner join {{ ref('dim_region') }} r on d.code_region = r.cd_region
where d.rn = 1
