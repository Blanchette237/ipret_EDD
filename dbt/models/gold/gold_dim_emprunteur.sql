-- Couche de consommation (BI) : dim_emprunteur
{{ config(alias='dim_emprunteur') }}

select * from {{ ref('dim_emprunteur') }}
