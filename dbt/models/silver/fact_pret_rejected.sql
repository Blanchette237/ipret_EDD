-- Prêts écartés de fact_pret (une dimension introuvable) et pourquoi
{{ config(materialized='incremental', unique_key='rejection_id') }}

select
    {{ dbt_utils.generate_surrogate_key(['p.id_pret']) }} as rejection_id,
    p.id_pret,
    p.dt_pret,
    p.id_emprunteur,
    p.cd_type_pret,
    p.cd_statut_pret,
    p.cd_periodicite_remboursement,
    convert_timezone('Europe/Paris', current_timestamp()) as rejected_at,
    case
        when e.id_dim_emprunteur is null                then 'emprunteur introuvable'
        when tp.id_dim_type_pret is null                then 'type de pret inconnu'
        when sp.id_dim_statut_pret is null              then 'statut du pret inconnu'
        when pr.id_dim_periodicite_remboursement is null then 'periodicite inconnue'
        when d.id_dim_date is null                      then 'date hors calendrier'
    end as rejected_reason
from {{ ref('stg_pret') }} as p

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
where e.id_dim_emprunteur is null
   or tp.id_dim_type_pret is null
   or sp.id_dim_statut_pret is null
   or pr.id_dim_periodicite_remboursement is null
   or d.id_dim_date is null
qualify row_number() over (partition by p.id_pret order by p.id_pret) = 1
