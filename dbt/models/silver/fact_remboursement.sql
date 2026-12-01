-- Table de faits REMBOURSEMENT : une ligne par remboursement.
-- Le remboursement dépend du prêt : au lieu de lier les deux tables de faits,
-- on relie le remboursement à TOUTES les dimensions du prêt (emprunteur, type,
-- statut, périodicité) en passant par stg_pret. ID_PRET reste une simple colonne.
select
    r.id_remboursement,
    r.id_pret,
    r.dt_remboursement,
    e.id_dim_emprunteur,
    tp.id_dim_type_pret,
    sp.id_dim_statut_pret,
    pr.id_dim_periodicite_remboursement,
    m.id_dim_mode_remboursement,
    d.id_dim_date,
    r.mt_rembourse,
    r.mt_capital_paye,
    r.mt_interet_paye
from {{ ref('stg_remboursement') }} as r
inner join {{ ref('stg_pret') }} as p
    on r.id_pret = p.id_pret

    left join {{ ref('dim_emprunteur') }} as e
        on p.id_emprunteur = e.id_emprunteur
       and (r.dt_remboursement < e.dbt_valid_to or e.dbt_valid_to is null)
       -- À activer en production (ici le snapshot est créé APRÈS les dates des prêts) :
       -- and r.dt_remboursement >= e.dbt_valid_from
    left join {{ ref('dim_type_pret') }} as tp
        on p.cd_type_pret = tp.cd_type_pret
    left join {{ ref('dim_statut_pret') }} as sp
        on p.cd_statut_pret = sp.cd_statut_pret
    left join {{ ref('dim_periodicite_remboursement') }} as pr
        on p.cd_periodicite_remboursement = pr.cd_periodicite_remboursement
    left join {{ ref('dim_date') }} as d
        on r.dt_remboursement = d.dt_date
    left join {{ ref('dim_mode_remboursement') }} as m
        on r.cd_mode_remboursement = m.cd_mode_remboursement
where e.id_dim_emprunteur is not null
  and tp.id_dim_type_pret is not null
  and sp.id_dim_statut_pret is not null
  and pr.id_dim_periodicite_remboursement is not null
  and m.id_dim_mode_remboursement is not null
  and d.id_dim_date is not null
qualify row_number() over (partition by r.id_remboursement order by e.dbt_valid_from) = 1
