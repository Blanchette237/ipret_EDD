-- Couche de consommation (BI) : dim_statut_pret
{{ config(alias='dim_statut_pret') }}

select * from {{ ref('dim_statut_pret') }}
