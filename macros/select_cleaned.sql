{# ------------------------------------------------------------------
   Nettoyage + numérotation des doublons des deux tables historisées.
   Utilisé à la fois par les modèles _stg_*_deduplicated et par les
   snapshots, pour que "dbt snapshot" fonctionne directement sur la
   zone bronze, avant tout "dbt run".
   ------------------------------------------------------------------ #}

{% macro select_emprunteur_cleaned() %}
with cleaned_emprunteur as (
    select
        try_to_number(trim(id_emprunteur))                         as id_emprunteur,
        {{ null_if_missing('lb_civilite_emprunteur') }}            as lb_civilite,
        {{ clean_text('lb_nom_emprunteur') }}                      as lb_nom,
        {{ clean_text('lb_prenom_emprunteur') }}                   as lb_prenom,
        {{ parse_date_fr('dt_naissance_emprunteur') }}             as dt_naissance,
        lower({{ null_if_missing('lb_email_emprunteur') }})        as lb_email,
        {{ null_if_missing('cd_postal_emprunteur') }}              as cd_postal,
        {{ clean_code('cd_type_emprunteur') }}                     as cd_type_emprunteur,
        {{ clean_code('cd_statut_emprunteur') }}                   as cd_statut_emprunteur
    from {{ source('bronze', 'emprunteur') }}
)
select *,
    row_number() over (
        partition by id_emprunteur
        order by lb_nom, lb_prenom
    ) as rn
from cleaned_emprunteur
{% endmacro %}

{% macro emprunteur_is_valid() -%}
    rn = 1
    and id_emprunteur is not null
    and lb_nom is not null
    and lb_prenom is not null
    and dt_naissance is not null
    and cd_type_emprunteur is not null
    and cd_statut_emprunteur is not null
{%- endmacro %}

{% macro select_pret_cleaned() %}
with cleaned_pret as (
    select
        try_to_number(trim(id_pret))                               as id_pret,
        {{ parse_date_fr('dt_pret') }}                             as dt_pret,
        {{ parse_amount_fr('mt_pret') }}                           as mt_pret,
        try_to_number(trim(nb_duree_remboursement))                as nb_duree_remboursement,
        {{ parse_amount_fr('tx_interet_pret', 8, 4) }}             as tx_interet_pret,
        {{ clean_code('cd_type_pret') }}                           as cd_type_pret,
        try_to_number(trim(id_emprunteur))                         as id_emprunteur,
        {{ clean_code('cd_statut_pret') }}                         as cd_statut_pret,
        {{ clean_code('cd_periodicite_remboursement') }}           as cd_periodicite_remboursement
    from {{ source('bronze', 'pret') }}
)
select *,
    row_number() over (
        partition by id_pret
        order by dt_pret, mt_pret
    ) as rn
from cleaned_pret
{% endmacro %}

{% macro pret_is_valid() -%}
    rn = 1
    and id_pret is not null
    and dt_pret is not null
    and mt_pret > 0
    and nb_duree_remboursement > 0
    and tx_interet_pret is not null
    and cd_type_pret is not null
    and id_emprunteur is not null
    and cd_statut_pret is not null
    and cd_periodicite_remboursement is not null
{%- endmacro %}
