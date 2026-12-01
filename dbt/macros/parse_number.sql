{#
  Convertit un TAUX ou une DURÉE écrit(e) en texte en NUMBER :
  '3,5' -> 3.5     '3.5' -> 3.5     '12' -> 12
  On enlève les espaces puis on remplace la virgule par un point.
  (Pour les MONTANTS, qui peuvent avoir des séparateurs de milliers, voir parse_montant.)
  Si la conversion échoue -> NULL (la ligne partira en rejet).
#}
{% macro parse_number(col, scale=2) -%}
    try_to_number(
        replace(replace(replace(replace(trim({{ col }}), ' ', ''), chr(160), ''), chr(8239), ''), ',', '.'),
        18, {{ scale }}
    )
{%- endmacro %}
