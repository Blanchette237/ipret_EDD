# Projet dbt ipret

Pipeline : Bronze (Talend) → staging → silver → gold, sur Snowflake (base IPRET).

## Ordre des commandes
```
dbt deps        # installe dbt_utils
dbt seed        # charge civilite_mapping + file_zone_geographique
dbt run -s staging
dbt snapshot    # historisation SCD2 des emprunteurs
dbt run         # silver + gold
dbt test
dbt docs generate && dbt docs serve
```

## Règles de modélisation
- Jamais de lien entre deux dimensions : chaque dimension embarque ses libellés.
- Jamais de lien entre deux tables de faits : fact_remboursement pointe vers
  les dimensions du prêt (emprunteur, type, statut, périodicité) ; ID_PRET y est
  une simple colonne.
