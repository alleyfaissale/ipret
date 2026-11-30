-- Un remboursement doit être égal à capital payé + intérêts payés (à 1 centime près).
-- Le test échoue s'il renvoie des lignes.
select id_remboursement, mt_rembourse, mt_capital_paye, mt_interet_paye
from {{ ref('fact_remboursement') }}
where abs(mt_rembourse - (mt_capital_paye + mt_interet_paye)) > 0.01
