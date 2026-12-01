-- Nettoyage des remboursements + numérotation des doublons (rn)
with cleaned as (
    select
        {{ clean_text('id_remboursement') }}               as id_remboursement,
        {{ clean_text('dt_remboursement') }}               as dt_remboursement_brute,
        {{ parse_date('dt_remboursement') }}               as dt_remboursement,
        {{ clean_text('mt_rembourse') }}                   as mt_rembourse_brut,
        {{ parse_montant('mt_rembourse') }}              as mt_rembourse,
        {{ parse_montant('mt_capital_paye') }}           as mt_capital_paye,
        {{ parse_montant('mt_interet_paye') }}           as mt_interet_paye,
        upper({{ clean_text('cd_mode_remboursement') }})   as cd_mode_remboursement,
        {{ clean_text('id_pret') }}                        as id_pret
    from {{ source('bronze', 'remboursement') }}
)

select
    *,
    row_number() over (partition by id_remboursement order by dt_remboursement desc) as rn
from cleaned
