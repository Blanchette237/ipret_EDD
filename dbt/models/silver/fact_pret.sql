-- Table de faits PRÊT : une ligne par prêt.
-- Les indicateurs de remboursement sont calculés depuis stg_remboursement
-- (et non depuis fact_remboursement : pas de lien entre tables de faits).
with remboursements_par_pret as (
    select
        id_pret,
        count(*)              as nb_remboursements,
        sum(mt_capital_paye)  as mt_capital_rembourse
    from {{ ref('stg_remboursement') }}
    group by id_pret
)

select
    p.id_pret,
    p.dt_pret,
    e.id_dim_emprunteur,
    tp.id_dim_type_pret,
    sp.id_dim_statut_pret,
    pr.id_dim_periodicite_remboursement,
    d.id_dim_date,
    p.mt_pret,
    p.nb_duree_remboursement,
    p.tx_interet_pret,
    coalesce(r.nb_remboursements, 0)                     as nb_remboursements,
    coalesce(r.mt_capital_rembourse, 0)                  as mt_capital_rembourse,
    p.mt_pret - coalesce(r.mt_capital_rembourse, 0)      as mt_restant_a_rembourser,
    case when r.id_pret is null then 1 else 0 end        as est_etat_initial
from {{ ref('stg_pret') }} as p
left join remboursements_par_pret as r
    on p.id_pret = r.id_pret

    left join {{ ref('dim_emprunteur') }} as e
        on p.id_emprunteur = e.id_emprunteur
       and (p.dt_pret < e.dbt_valid_to or e.dbt_valid_to is null)
       -- À activer en production (ici le snapshot est créé APRÈS les dates des prêts) :
       -- and p.dt_pret >= e.dbt_valid_from
    left join {{ ref('dim_type_pret') }} as tp
        on p.cd_type_pret = tp.cd_type_pret
    left join {{ ref('dim_statut_pret') }} as sp
        on p.cd_statut_pret = sp.cd_statut_pret
    left join {{ ref('dim_periodicite_remboursement') }} as pr
        on p.cd_periodicite_remboursement = pr.cd_periodicite_remboursement
    left join {{ ref('dim_date') }} as d
        on p.dt_pret = d.dt_date
where e.id_dim_emprunteur is not null
  and tp.id_dim_type_pret is not null
  and sp.id_dim_statut_pret is not null
  and pr.id_dim_periodicite_remboursement is not null
  and d.id_dim_date is not null
qualify row_number() over (partition by p.id_pret order by e.dbt_valid_from) = 1
