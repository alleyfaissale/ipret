with cleaned_zone_geographique as
(
    select
        nullif(lpad(trim(code_commune_postal), 5, '0'), '') as code_commune_postal,
        {{ clean_text('initcap(nom_commune_complet)') }} as lb_commune,
        nullif(lpad(trim(code_postal), 5, '0'), '') as code_postal,
        case
            when nullif(trim(code_departement), '') is null then null
            when length(trim(code_departement)) = 1 then lpad(trim(code_departement), 2, '0')
            else upper(trim(code_departement))
        end as code_departement,
        {{ clean_text('nom_departement') }} as lb_departement,
        case
            when nullif(trim(code_region), '') is null then null
            when length(trim(code_region)) = 1 then lpad(trim(code_region), 2, '0')
            else trim(code_region)
        end as code_region,
        {{ clean_text('nom_region') }} as lb_region
    from {{ ref('file_zone_geographique') }}
)
select *,
    row_number() over (
        partition by code_commune_postal, code_postal
        order by lb_commune
    ) as rn
from cleaned_zone_geographique
