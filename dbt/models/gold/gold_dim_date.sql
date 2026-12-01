-- Calendrier gold : uniquement la période couverte par les deux tables de faits
{{ config(alias='dim_date') }}

with bornes as (
    select min(id_dim_date) as min_dt, max(id_dim_date) as max_dt
    from (
        select id_dim_date from {{ ref('fact_pret') }}
        union all
        select id_dim_date from {{ ref('fact_remboursement') }}
    )
)

select d.*
from {{ ref('dim_date') }} as d
inner join bornes as b
    on d.id_dim_date between b.min_dt and b.max_dt
