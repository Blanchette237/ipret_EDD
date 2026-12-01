{#
  Nettoie un texte :
  - enlève les espaces au début / à la fin
  - remplace les espaces multiples par un seul espace
  - transforme en NULL les valeurs "vides" : '', '-', 'N/A', 'NULL'
#}
{% macro clean_text(col) -%}
    case
        when upper(trim(regexp_replace({{ col }}, '\\s+', ' '))) in ('', '-', 'N/A', 'NULL') then null
        else trim(regexp_replace({{ col }}, '\\s+', ' '))
    end
{%- endmacro %}
