-- Dimension date : une ligne par jour du 01/01/2000 au 31/12/2039.
-- Toutes les périodes (mois, trimestre, semestre, année) sont dans la même table.
with generate_date as (
    select dateadd(day, seq4(), '2000-01-01'::date) as dt_date
    from table(generator(rowcount => 14610))
)

select
    to_number(to_char(dt_date, 'YYYYMMDD'))   as id_dim_date,
    dt_date,
    day(dt_date)                              as nb_jour,
    decode(dayofweek(dt_date),
        0, 'Dimanche', 1, 'Lundi', 2, 'Mardi', 3, 'Mercredi',
        4, 'Jeudi', 5, 'Vendredi', 6, 'Samedi')  as lb_jour,
    month(dt_date)                            as nb_mois,
    decode(month(dt_date),
        1, 'Janvier', 2, 'Février', 3, 'Mars', 4, 'Avril', 5, 'Mai', 6, 'Juin',
        7, 'Juillet', 8, 'Août', 9, 'Septembre', 10, 'Octobre', 11, 'Novembre', 12, 'Décembre') as lb_mois,
    quarter(dt_date)                          as nb_trimestre,
    'T' || quarter(dt_date)                   as lb_trimestre,
    case when quarter(dt_date) in (1, 2) then 1 else 2 end         as nb_semestre,
    'S' || case when quarter(dt_date) in (1, 2) then 1 else 2 end  as lb_semestre,
    year(dt_date)                             as nb_annee
from generate_date
