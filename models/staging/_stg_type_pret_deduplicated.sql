with cleaned_type_pret as
(
select {{ clean_code('cd_type_pret') }} as cd_type_pret,
       {{ clean_text('lb_type_pret') }} as lb_type_pret
from {{ source('bronze', 'type_pret') }}
)
select *,
    row_number() over (
        partition by cd_type_pret
        order by lb_type_pret
    ) as rn
from cleaned_type_pret
