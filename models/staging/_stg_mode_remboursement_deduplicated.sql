with cleaned_mode_remboursement as
(
select {{ clean_code('cd_mode_remboursement') }} as cd_mode_remboursement,
       {{ clean_text('lb_mode_remboursement') }} as lb_mode_remboursement
from {{ source('bronze', 'mode_remboursement') }}
)
select *,
    row_number() over (
        partition by cd_mode_remboursement
        order by lb_mode_remboursement
    ) as rn
from cleaned_mode_remboursement
