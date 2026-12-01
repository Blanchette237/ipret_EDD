-- Couche de consommation (BI) : dim_mode_remboursement
{{ config(alias='dim_mode_remboursement') }}

select * from {{ ref('dim_mode_remboursement') }}
