{{
    config(
        materialized='incremental',
        unique_key='rejection_id'
    )
}}

select
       {{ dbt_utils.generate_surrogate_key(['code_commune_postal', 'lb_commune', 'code_postal', 'code_departement', 'code_region', 'rn']) }} as rejection_id,
       code_commune_postal, lb_commune, code_postal, code_departement, lb_departement, code_region, lb_region,
       convert_timezone('Europe/Paris', current_timestamp()) as rejected_at,
       case
            when code_commune_postal is null then 'missing commune code'
            when code_postal is null then 'missing postal code'
            when code_departement is null then 'missing departement code'
            when lb_departement is null then 'missing departement name'
            when code_region is null then 'missing region code'
            when lb_region is null then 'missing region name'
            when rn > 1 then 'deduplicate key'
        end as rejected_reason
from {{ ref('_stg_zone_geographique_deduplicated') }}
where rn > 1
    or code_commune_postal is null
    or code_postal is null
    or code_departement is null
    or lb_departement is null
    or code_region is null
    or lb_region is null
