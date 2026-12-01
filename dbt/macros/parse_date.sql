{#
  Convertit un texte en DATE selon sa forme exacte (5 formats trouvés au profilage) :
    99/99/9999 -> DD/MM/YYYY      99-99-9999 -> DD-MM-YYYY
    99.99.9999 -> DD.MM.YYYY      9999-99-99 -> YYYY-MM-DD
    99/99/99   -> DD/MM/YY  (si la date tombe dans le futur, on recule de 100 ans :
                             '01/01/85' = 1985 et pas 2085)
  Toute autre forme donne NULL (la ligne partira en rejet).
#}
{% macro parse_date(col) -%}
    case
        when regexp_like(trim({{ col }}), '[0-9]{2}/[0-9]{2}/[0-9]{4}')   then try_to_date(trim({{ col }}), 'DD/MM/YYYY')
        when regexp_like(trim({{ col }}), '[0-9]{2}-[0-9]{2}-[0-9]{4}')   then try_to_date(trim({{ col }}), 'DD-MM-YYYY')
        when regexp_like(trim({{ col }}), '[0-9]{2}[.][0-9]{2}[.][0-9]{4}') then try_to_date(trim({{ col }}), 'DD.MM.YYYY')
        when regexp_like(trim({{ col }}), '[0-9]{4}-[0-9]{2}-[0-9]{2}')   then try_to_date(trim({{ col }}), 'YYYY-MM-DD')
        when regexp_like(trim({{ col }}), '[0-9]{2}/[0-9]{2}/[0-9]{2}')   then
            case
                when try_to_date(trim({{ col }}), 'DD/MM/YY') > current_date()
                    then dateadd(year, -100, try_to_date(trim({{ col }}), 'DD/MM/YY'))
                else try_to_date(trim({{ col }}), 'DD/MM/YY')
            end
    end
{%- endmacro %}
