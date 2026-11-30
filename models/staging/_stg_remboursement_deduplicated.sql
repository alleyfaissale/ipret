with cleaned_remboursement as
(
select try_to_number(trim(id_remboursement))          as id_remboursement,
       {{ parse_date_fr('dt_remboursement') }}        as dt_remboursement,
       {{ parse_amount_fr('mt_rembourse') }}          as mt_rembourse,
       {{ parse_amount_fr('mt_capital_paye') }}       as mt_capital_paye,
       {{ parse_amount_fr('mt_interet_paye') }}       as mt_interet_paye,
       {{ clean_code('cd_mode_remboursement') }}      as cd_mode_remboursement,
       try_to_number(trim(id_pret))                   as id_pret
from {{ source('bronze', 'remboursement') }}
)
select *,
    row_number() over (
        partition by id_remboursement
        order by dt_remboursement
    ) as rn
from cleaned_remboursement
