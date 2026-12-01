{#
  Convertit un MONTANT écrit en texte en NUMBER(18,2), quel que soit le séparateur :
    '444 000,00' -> 444000.00      (virgule décimale, espace des milliers)
    '1500.50'    -> 1500.50        (point décimal)
    '1.234,56'   -> 1234.56        (point des milliers, virgule décimale)
    '1,234.56'   -> 1234.56        (virgule des milliers, point décimal)
    '2000'       -> 2000.00

  Règle : le séparateur DÉCIMAL est le dernier point ou la dernière virgule
  suivi(e) de 1 ou 2 chiffres en fin de valeur. Tous les autres points / virgules
  sont des séparateurs de milliers et sont supprimés.
  Étapes :
    1. on enlève les espaces (normaux, insécables)
    2. on marque le séparateur décimal par '#'
    3. on supprime les points / virgules restants (milliers)
    4. on remplace '#' par '.'
  Si la conversion échoue -> NULL (la ligne partira en rejet).
#}
{% macro parse_montant(col) -%}
    try_to_number(
        replace(
            regexp_replace(
                regexp_replace(
                    replace(replace(replace(trim({{ col }}), ' ', ''), chr(160), ''), chr(8239), ''),
                    '[.,]([0-9]{1,2})$', '#\\1'
                ),
                '[.,]', ''
            ),
            '#', '.'
        ),
        18, 2
    )
{%- endmacro %}
