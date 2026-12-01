-- Remboursements écartés de fact_remboursement et pourquoi
{{ config(materialized='incremental', unique_key='rejection_id') }}

select
    {{ dbt_utils.generate_surrogate_key(['r.id_remboursement']) }} as rejection_id,
    r.id_remboursement,
    r.id_pret,
    r.dt_remboursement,
    r.cd_mode_remboursement,
    convert_timezone('Europe/Paris', current_timestamp()) as rejected_at,
    case
        when p.id_pret is null                          then 'pret introuvable'
        when e.id_dim_emprunteur is null                then 'emprunteur introuvable'
        when tp.id_dim_type_pret is null                then 'type de pret inconnu'
        when sp.id_dim_statut_pret is null              then 'statut du pret inconnu'
        when pr.id_dim_periodicite_remboursement is null then 'periodicite inconnue'
        when m.id_dim_mode_remboursement is null        then 'mode de remboursement inconnu'
        when d.id_dim_date is null                      then 'date hors calendrier'
    end as rejected_reason
from {{ ref('stg_remboursement') }} as r
left join {{ ref('stg_pret') }} as p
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
where p.id_pret is null
   or e.id_dim_emprunteur is null
   or tp.id_dim_type_pret is null
   or sp.id_dim_statut_pret is null
   or pr.id_dim_periodicite_remboursement is null
   or m.id_dim_mode_remboursement is null
   or d.id_dim_date is null
qualify row_number() over (partition by r.id_remboursement order by r.id_remboursement) = 1
