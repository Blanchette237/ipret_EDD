-- Dimension emprunteur historisée (SCD2 via snap_emprunteur).
-- Schéma en ÉTOILE : type, statut et géographie sont copiés DANS la dimension
-- (aucun lien vers une autre dimension). Les jointures se font sur le staging.
select
    row_number() over (order by s.dbt_scd_id)                 as id_dim_emprunteur,
    s.dbt_scd_id,
    s.dbt_valid_from,
    s.dbt_valid_to,
    case when s.dbt_valid_to is null then 1 else 0 end         as is_current_version,
    s.id_emprunteur,
    s.lb_civilite_emprunteur,
    s.lb_nom_emprunteur,
    s.lb_prenom_emprunteur,
    s.dt_naissance_emprunteur,
    s.lb_email_emprunteur,
    s.cd_type_emprunteur,
    t.lb_type_emprunteur,
    s.cd_statut_emprunteur,
    st.lb_statut_emprunteur,
    s.cd_postal_emprunteur,
    coalesce(g.cd_departement, 'INCONNU')                      as cd_departement,
    coalesce(g.lb_departement, 'INCONNU')                      as lb_departement,
    coalesce(g.cd_region, 'INCONNU')                           as cd_region,
    coalesce(g.lb_region, 'INCONNU')                           as lb_region,
    coalesce(g.cd_pays, 'INCONNU')                             as cd_pays,
    coalesce(g.lb_pays, 'INCONNU')                             as lb_pays
from {{ ref('snap_emprunteur') }} as s
left join {{ ref('stg_type_emprunteur') }} as t
    on s.cd_type_emprunteur = t.cd_type_emprunteur
left join {{ ref('stg_statut_emprunteur') }} as st
    on s.cd_statut_emprunteur = st.cd_statut_emprunteur
left join {{ ref('stg_code_postal') }} as g
    on s.cd_postal_emprunteur = g.cd_postal
where t.cd_type_emprunteur is not null
  and st.cd_statut_emprunteur is not null
