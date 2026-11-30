with distinct_region as (
    select distinct code_region, lb_region
    from {{ ref('stg_zone_geographique') }}
),
deduplicate_region as (
    select code_region, lb_region,
           row_number() over (partition by code_region order by lb_region) as rn
    from distinct_region
)
select  row_number() over (order by code_region) as id_dim_region,
        code_region as cd_region,
        lb_region
from deduplicate_region
where rn = 1
