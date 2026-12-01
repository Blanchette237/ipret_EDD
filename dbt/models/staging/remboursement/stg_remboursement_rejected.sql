-- Remboursements rejetés et motif du rejet
{{ config(materialized='incremental', unique_key='rejection_id') }}

select
    {{ dbt_utils.generate_surrogate_key(['id_remboursement', 'dt_remboursement_brute', 'mt_rembourse_brut',
        'cd_mode_remboursement', 'id_pret', 'rn']) }} as rejection_id,
    id_remboursement,
    dt_remboursement_brute,
    mt_rembourse_brut,
    cd_mode_remboursement,
    id_pret,
    convert_timezone('Europe/Paris', current_timestamp()) as rejected_at,
    case
        when id_remboursement is null       then 'identifiant manquant'
        when dt_remboursement is null       then 'date de remboursement manquante ou illisible'
        when mt_rembourse is null           then 'montant manquant ou illisible'
        when mt_rembourse <= 0              then 'montant negatif ou nul'
        when cd_mode_remboursement is null  then 'mode de remboursement manquant'
        when id_pret is null                then 'pret manquant'
        when rn > 1                         then 'doublon'
    end as rejected_reason
from {{ ref('stg_remboursement_deduplicated') }}
where rn > 1
   or id_remboursement is null
   or dt_remboursement is null
   or mt_rembourse is null
   or mt_rembourse <= 0
   or cd_mode_remboursement is null
   or id_pret is null
