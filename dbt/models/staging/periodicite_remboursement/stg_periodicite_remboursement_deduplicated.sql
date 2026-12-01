-- Nettoyage de periodicite_remboursement + numérotation des doublons (rn)
with cleaned as (
    select
        upper({{ clean_text('cd_periodicite_remboursement') }}) as cd_periodicite_remboursement,
        {{ clean_text('lb_periodicite_remboursement') }} as lb_periodicite_remboursement
    from {{ source('bronze', 'periodicite_remboursement') }}
)

select
    *,
    row_number() over (partition by cd_periodicite_remboursement order by lb_periodicite_remboursement) as rn
from cleaned
