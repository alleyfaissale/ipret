with cleaned_type_emprunteur as
(
select {{ clean_code('cd_type_emprunteur') }} as cd_type_emprunteur,
       {{ clean_text('lb_type_emprunteur') }} as lb_type_emprunteur
from {{ source('bronze', 'type_emprunteur') }}
)
select *,
    row_number() over (
        partition by cd_type_emprunteur
        order by lb_type_emprunteur
    ) as rn
from cleaned_type_emprunteur
