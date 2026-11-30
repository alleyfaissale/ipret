-- Contrôle qualité métier : un emprunteur devrait être majeur le jour de son prêt.
-- Avertissement seulement (severity warn) : on signale les cas sans bloquer le pipeline.
{{ config(severity='warn') }}

select p.id_pret, e.id_emprunteur, e.dt_naissance, c.dt_calendar as dt_pret
from {{ ref('fact_pret') }} p
    inner join {{ ref('dim_emprunteur') }} e on p.id_dim_emprunteur = e.id_dim_emprunteur
    inner join {{ ref('dim_calendar') }} c on p.id_dim_calendar = c.id_dim_calendar
where datediff(year, e.dt_naissance, c.dt_calendar) < 18
