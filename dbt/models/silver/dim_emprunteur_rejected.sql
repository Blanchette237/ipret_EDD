-- Emprunteurs écartés de dim_emprunteur (code type ou statut inconnu = code orphelin)
{{ config(materialized='incremental', unique_key='rejection_id') }}

select
    {{ dbt_utils.generate_surrogate_key(['s.dbt_scd_id']) }} as rejection_id,
    s.id_emprunteur,
    s.cd_type_emprunteur,
    s.cd_statut_emprunteur,
    convert_timezone('Europe/Paris', current_timestamp()) as rejected_at,
    case
        when t.cd_type_emprunteur is null    then 'type emprunteur inconnu'
        when st.cd_statut_emprunteur is null then 'statut emprunteur inconnu'
    end as rejected_reason
from {{ ref('snap_emprunteur') }} as s
left join {{ ref('stg_type_emprunteur') }} as t
    on s.cd_type_emprunteur = t.cd_type_emprunteur
left join {{ ref('stg_statut_emprunteur') }} as st
    on s.cd_statut_emprunteur = st.cd_statut_emprunteur
where t.cd_type_emprunteur is null
   or st.cd_statut_emprunteur is null
