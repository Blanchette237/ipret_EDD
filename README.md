# iPrêt – Projet End to End EDD

Entrepôt de données de suivi des prêts : **Google Drive → Talend → Snowflake → dbt**, architecture **Bronze / Silver / Gold**.

## Structure du dépôt

```
snowflake/   scripts SQL (création base, schéma, tables bronze)
talend/      export du projet Talend ipret_ingestion + job master (.sh / .bat)
dbt/         projet dbt "ipret" (models, seeds, snapshots, tests)
docs/        schémas, captures, notes pour la présentation
```

## Lancer la démo

1. `snowflake/01_create_bronze.sql` dans Snowflake
2. `talend/.../ipret_master_run.sh` (ou `.bat`)
3. Dans `dbt/` : `dbt snapshot` → `dbt run` → `dbt test` → `dbt docs generate` → `dbt docs serve`

Voir [ROADMAP.md](ROADMAP.md) pour le suivi des tâches.
