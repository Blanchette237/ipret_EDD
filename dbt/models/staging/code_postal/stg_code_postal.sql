-- Une ligne par code postal avec son département, sa région et son pays.
-- (un code postal couvre plusieurs communes : on garde la première, le département
--  et la région sont les mêmes dans l'immense majorité des cas)
with cleaned as (
    select
        lpad(trim(code_postal), 5, '0')                              as cd_postal,
        lpad(trim(code_departement), 2, '0')                         as cd_departement,
        initcap({{ clean_text('nom_departement') }})                 as lb_departement,
        lpad(trim(code_region), 2, '0')                              as cd_region,
        {{ clean_text('nom_region') }}                               as lb_region,
        'FR'                                                         as cd_pays,
        'France'                                                     as lb_pays,
        code_commune_postal
    from {{ ref('file_zone_geographique') }}
    where nullif(trim(code_postal), '') is not null
)

select cd_postal, cd_departement, lb_departement, cd_region, lb_region, cd_pays, lb_pays
from cleaned
qualify row_number() over (partition by cd_postal order by code_commune_postal) = 1
