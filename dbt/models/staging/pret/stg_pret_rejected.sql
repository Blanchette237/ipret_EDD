-- Prêts rejetés et motif du rejet
{{ config(materialized='incremental', unique_key='rejection_id') }}

select
    {{ dbt_utils.generate_surrogate_key(['id_pret', 'dt_pret_brute', 'mt_pret_brut', 'id_emprunteur',
        'cd_type_pret', 'cd_statut_pret', 'cd_periodicite_remboursement', 'rn']) }} as rejection_id,
    id_pret,
    dt_pret_brute,
    mt_pret_brut,
    id_emprunteur,
    cd_type_pret,
    cd_statut_pret,
    cd_periodicite_remboursement,
    convert_timezone('Europe/Paris', current_timestamp()) as rejected_at,
    case
        when id_pret is null                       then 'identifiant manquant'
        when dt_pret is null                       then 'date du pret manquante ou illisible'
        when mt_pret is null                       then 'montant manquant ou illisible'
        when mt_pret <= 0                          then 'montant negatif ou nul'
        when id_emprunteur is null                 then 'emprunteur manquant'
        when cd_type_pret is null                  then 'type de pret manquant'
        when cd_statut_pret is null                then 'statut du pret manquant'
        when cd_periodicite_remboursement is null  then 'periodicite manquante'
        when rn > 1                                then 'doublon'
    end as rejected_reason
from {{ ref('stg_pret_deduplicated') }}
where rn > 1
   or id_pret is null
   or dt_pret is null
   or mt_pret is null
   or mt_pret <= 0
   or id_emprunteur is null
   or cd_type_pret is null
   or cd_statut_pret is null
   or cd_periodicite_remboursement is null
