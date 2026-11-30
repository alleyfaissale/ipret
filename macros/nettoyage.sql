{# ------------------------------------------------------------------
   Macros de nettoyage réutilisées par les modèles staging et les snapshots
   ------------------------------------------------------------------ #}

{# Libellé : supprime les espaces en trop (début, fin, espaces multiples) #}
{% macro clean_text(col) -%}
    nullif(trim(regexp_replace({{ col }}, '\\s+', ' ')), '')
{%- endmacro %}

{# Code : supprime les espaces et met en majuscules ('MR003 ' -> 'MR003') #}
{% macro clean_code(col) -%}
    nullif(upper(trim({{ col }})), '')
{%- endmacro %}

{# Valeur manquante : '', 'NULL', 'N/A' et '-' deviennent NULL #}
{% macro null_if_missing(col) -%}
    case
        when upper(trim({{ col }})) in ('', 'NULL', 'N/A', '-') then null
        else trim({{ col }})
    end
{%- endmacro %}

{# Date : accepte les 5 formats présents dans les fichiers
   JJ/MM/AAAA, AAAA-MM-JJ, JJ-MM-AAAA, JJ.MM.AAAA et JJ/MM/AA #}
{% macro parse_date_fr(col) -%}
    case
        when regexp_like(trim({{ col }}), '^[0-9]{2}/[0-9]{2}/[0-9]{4}$') then try_to_date(trim({{ col }}), 'DD/MM/YYYY')
        when regexp_like(trim({{ col }}), '^[0-9]{4}-[0-9]{2}-[0-9]{2}$') then try_to_date(trim({{ col }}), 'YYYY-MM-DD')
        when regexp_like(trim({{ col }}), '^[0-9]{2}-[0-9]{2}-[0-9]{4}$') then try_to_date(trim({{ col }}), 'DD-MM-YYYY')
        when regexp_like(trim({{ col }}), '^[0-9]{2}[.][0-9]{2}[.][0-9]{4}$') then try_to_date(trim({{ col }}), 'DD.MM.YYYY')
        when regexp_like(trim({{ col }}), '^[0-9]{2}/[0-9]{2}/[0-9]{2}$') then try_to_date(trim({{ col }}), 'DD/MM/YY')
    end
{%- endmacro %}

{# Montant ou taux : '444 000,00', '18400.00', '12 000,00 €', '0,73 %'
   -> on ne garde que chiffres, virgule, point et signe, puis virgule -> point #}
{% macro parse_amount_fr(col, precision=18, scale=2) -%}
    try_to_number(replace(regexp_replace(trim({{ col }}), '[^0-9,.-]', ''), ',', '.'), {{ precision }}, {{ scale }})
{%- endmacro %}
