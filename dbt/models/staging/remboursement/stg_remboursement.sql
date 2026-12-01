-- Remboursements propres : une ligne par remboursement
select
    id_remboursement,
    dt_remboursement,
    mt_rembourse,
    coalesce(mt_capital_paye, 0) as mt_capital_paye,
    coalesce(mt_interet_paye, 0) as mt_interet_paye,
    cd_mode_remboursement,
    id_pret
from {{ ref('stg_remboursement_deduplicated') }}
where rn = 1
  and id_remboursement is not null
  and dt_remboursement is not null
  and mt_rembourse > 0
  and cd_mode_remboursement is not null
  and id_pret is not null
