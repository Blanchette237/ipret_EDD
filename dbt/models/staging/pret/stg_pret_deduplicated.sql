-- Nettoyage des prêts + numérotation des doublons (rn)
with cleaned as (
    select
        {{ clean_text('id_pret') }}                                 as id_pret,
        {{ clean_text('dt_pret') }}                                 as dt_pret_brute,
        {{ parse_date('dt_pret') }}                                 as dt_pret,
        {{ clean_text('mt_pret') }}                                 as mt_pret_brut,
        {{ parse_montant('mt_pret') }}                               as mt_pret,
        {{ parse_number('nb_duree_remboursement', 0) }}             as nb_duree_remboursement,
        {{ parse_number('tx_interet_pret', 4) }}                    as tx_interet_pret,
        upper({{ clean_text('cd_type_pret') }})                     as cd_type_pret,
        {{ clean_text('id_emprunteur') }}                           as id_emprunteur,
        upper({{ clean_text('cd_statut_pret') }})                   as cd_statut_pret,
        upper({{ clean_text('cd_periodicite_remboursement') }})     as cd_periodicite_remboursement
    from {{ source('bronze', 'pret') }}
)

select
    *,
    row_number() over (partition by id_pret order by dt_pret desc) as rn
from cleaned
