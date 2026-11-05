# Roadmap – Projet END TO END EDD « iPrêt »

**Présentation : mercredi 2 décembre 2026 (10 min)**
Stack : Google Drive → Talend → Snowflake (Bronze) → dbt (Silver / Gold) → dbt Cloud

Organisation Trello conseillée : 1 liste par phase, + 3 listes de statut à droite : `En cours`, `Bloqué`, `Terminé`.
Astuce : copie toutes les lignes d'une phase et colle-les dans « Ajouter une carte » → Trello propose de créer **une carte par ligne**.

---

## Semaine 1 (5 → 11 nov) — Préparation & Bronze

### Liste « 0. Setup »
- Créer le dépôt GitHub ipret-end-to-end et le cloner en local
- Créer un compte / vérifier l'accès Snowflake (warehouse, rôle)
- Installer Python + dbt-snowflake (pip install dbt-snowflake)
- Vérifier l'installation de Talend Open Studio
- Créer un compte dbt Cloud

### Liste « 1. Fichiers sources »
- Récupérer les 9 fichiers CSV dans « Commun – Module EDD > Labs – END_TO_END_PROJECT »
- Déposer les CSV dans un dossier Google Drive dédié
- Analyser chaque CSV (colonnes, types, séparateur, encodage, doublons, valeurs vides)
- Identifier les clés (clés primaires / étrangères) entre les 9 fichiers

### Liste « 2. Snowflake – Bronze »
- Écrire le script SQL : CREATE DATABASE ipret
- Écrire le script SQL : CREATE SCHEMA bronze
- Écrire les CREATE TABLE des 9 tables bronze
- Tester le script complet (DROP DATABASE puis relancer de zéro)

## Semaine 2 (12 → 18 nov) — Ingestion Talend

### Liste « 3. Talend – Ingestion »
- Créer le projet Talend ipret_ingestion
- Configurer la connexion Google Drive dans Talend
- Configurer la connexion Snowflake dans Talend (métadonnées)
- Créer le job d'alimentation table 1
- Créer le job d'alimentation table 2
- Créer le job d'alimentation table 3
- Créer le job d'alimentation table 4
- Créer le job d'alimentation table 5
- Créer le job d'alimentation table 6
- Créer le job d'alimentation table 7
- Créer le job d'alimentation table 8
- Créer le job d'alimentation table 9
- Créer le job master qui appelle les 9 jobs (tRunJob)
- Exporter le job master (Build Job → .sh / .bat)
- Vérifier les volumes chargés dans chaque table bronze

## Semaine 3 (19 → 25 nov) — dbt Silver / Gold

### Liste « 4. dbt – Mise en place »
- dbt init ipret + connexion Snowflake (profiles.yml)
- dbt debug : vérifier la connexion
- Créer l'arborescence models/bronze, models/silver, models/gold
- Déclarer les 9 tables bronze dans sources.yml (source())
- Ajouter les seeds (fichiers de référence) + dbt seed

### Liste « 5. dbt – Silver (nettoyage) »
- Déduplication des données
- Gestion des valeurs manquantes
- Gestion des rejets (table/modèle des lignes rejetées)
- Créer les modèles silver avec ref()

### Liste « 6. dbt – Gold (modélisation dimensionnelle) »
- Concevoir le schéma en étoile (faits / dimensions) sur papier
- Créer les dimensions
- Créer la (ou les) table(s) de faits
- Créer les snapshots SCD Type 2 sur les dimensions concernées (dbt snapshot)

## Semaine 4 (26 nov → 1er déc) — Qualité, Cloud & démo

### Liste « 7. Tests & doc »
- Tests génériques (unique, not_null, relationships, accepted_values)
- Tests unitaires dbt (unit_tests)
- Descriptions des modèles et colonnes dans les .yml
- dbt docs generate + dbt docs serve (vérifier le lineage graph)

### Liste « 8. dbt Cloud & orchestration »
- Connecter le dépôt GitHub à dbt Cloud
- Configurer l'environnement / connexion Snowflake dans dbt Cloud
- Créer un job dbt Cloud (snapshot → run → test)
- Planifier (orchestrer) le job
- Vérifier le même résultat que dbt Core

### Liste « 9. Répétition de la démo »
- Démo étape 1 : DROP + relancer le script de création de la base
- Démo étape 2 : script des tables bronze
- Démo étape 3 : lancer le .sh/.bat du job master Talend
- Démo étape 4 : montrer les données en bronze
- Démo étape 5 : dbt snapshot + expliquer SCD Type 2
- Démo étape 6 : dbt run
- Démo étape 7 : dbt test (succès / échecs / warnings)
- Démo étape 8 : dbt docs generate / serve + lineage
- Démo étape 9 : lancer le job sur dbt Cloud
- Répétition chronométrée (≤ 10 min)
