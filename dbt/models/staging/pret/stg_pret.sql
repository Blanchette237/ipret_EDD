-- Prêts propres : une ligne par prêt, date et montant lisibles, codes renseignés
select
    id_pret,
    dt_pret,
    mt_pret,
    nb_duree_remboursement,
    tx_interet_pret,
    cd_type_pret,
    id_emprunteur,
    cd_statut_pret,
    cd_periodicite_remboursement
from {{ ref('stg_pret_deduplicated') }}
where rn = 1
  and id_pret is not null
  and dt_pret is not null
  and mt_pret > 0
  and id_emprunteur is not null
  and cd_type_pret is not null
  and cd_statut_pret is not null
  and cd_periodicite_remboursement is not null
