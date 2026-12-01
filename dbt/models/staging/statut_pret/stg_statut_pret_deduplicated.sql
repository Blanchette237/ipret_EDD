-- Nettoyage de statut_pret + numérotation des doublons (rn)
with cleaned as (
    select
        upper({{ clean_text('cd_statut_pret') }}) as cd_statut_pret,
        {{ clean_text('lb_statut_pret') }} as lb_statut_pret
    from {{ source('bronze', 'statut_pret') }}
)

select
    *,
    row_number() over (partition by cd_statut_pret order by lb_statut_pret) as rn
from cleaned
