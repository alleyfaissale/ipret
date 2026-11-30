-- Un code postal peut couvrir plusieurs communes : on garde un code postal
-- par ligne, rattaché à son département, avec le nombre de communes desservies.
with code_postal as (
    select code_postal, code_departement,
           count(*) over (partition by code_postal) as nb_communes,
           row_number() over (partition by code_postal order by code_departement, lb_commune) as rn
    from {{ ref('stg_zone_geographique') }}
)
select  row_number() over (order by code_postal) as id_dim_code_postal,
        code_postal as cd_postal,
        nb_communes,
        d.id_dim_departement
from code_postal cp
    inner join {{ ref('dim_departement') }} d on cp.code_departement = d.cd_departement
where cp.rn = 1
