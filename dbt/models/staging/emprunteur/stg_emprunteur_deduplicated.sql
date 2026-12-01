-- Nettoyage des emprunteurs + numérotation des doublons (rn)
with cleaned as (
    select
        {{ clean_text('e.id_emprunteur') }}                          as id_emprunteur,
        coalesce(c.civilite, 'INCONNU')                              as lb_civilite_emprunteur,
        initcap({{ clean_text('e.lb_nom_emprunteur') }})             as lb_nom_emprunteur,
        initcap({{ clean_text('e.lb_prenom_emprunteur') }})          as lb_prenom_emprunteur,
        {{ clean_text('e.dt_naissance_emprunteur') }}                as dt_naissance_brute,
        {{ parse_date('e.dt_naissance_emprunteur') }}                as dt_naissance_emprunteur,
        lower({{ clean_text('e.lb_email_emprunteur') }})             as lb_email_emprunteur,
        case
            when regexp_like({{ clean_text('e.cd_postal_emprunteur') }}, '[0-9]{4,5}')
                then lpad({{ clean_text('e.cd_postal_emprunteur') }}, 5, '0')
        end                                                          as cd_postal_emprunteur,
        upper({{ clean_text('e.cd_type_emprunteur') }})              as cd_type_emprunteur,
        upper({{ clean_text('e.cd_statut_emprunteur') }})            as cd_statut_emprunteur
    from {{ source('bronze', 'emprunteur') }} as e
    left join {{ ref('civilite_mapping') }} as c
        on upper({{ clean_text('e.lb_civilite_emprunteur') }}) = c.civilite_source
)

select
    *,
    row_number() over (partition by id_emprunteur order by lb_nom_emprunteur, lb_prenom_emprunteur) as rn
from cleaned
