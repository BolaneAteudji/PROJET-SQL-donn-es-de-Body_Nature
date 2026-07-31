# Base de données commerciale Body Nature (Merise + SQL)

![SQLite](https://img.shields.io/badge/SQLite-003B57?style=flat&logo=sqlite&logoColor=white)
![SQL](https://img.shields.io/badge/SQL-CC2927?style=flat)

Conception et implémentation d'une base de données relationnelle pour Body Nature, fabricant de produits écologiques distribués à domicile par des conseillers. Le projet couvre toute la chaîne, de l'analyse du besoin en méthode Merise jusqu'à l'implémentation SQL et un jeu de requêtes d'analyse.

> **Objectif** : modéliser la gestion des commandes (du catalogue à la facture) à partir d'un énoncé volontairement ambigu, en explicitant les hypothèses, puis implémenter et interroger la base sous SQLite.

## Sommaire

- [Démarche Merise](#démarche-merise)
- [Schéma relationnel](#schéma-relationnel)
- [Contraintes d'intégrité](#contraintes-dintégrité)
- [Requêtes d'analyse](#requêtes-danalyse)
- [Exécution](#exécution)
- [Contenu du dépôt](#contenu-du-dépôt)

## Démarche Merise

La modélisation suit les étapes classiques de la méthode : dictionnaire des données et des propriétés, règles de gestion, modèle conceptuel (MCD) avec cardinalités, puis passage au modèle logique (MLD).

Règles de gestion principales retenues :

- Un client peut passer plusieurs commandes, une commande appartient à un seul client.
- Un conseiller gère une ou plusieurs commandes, une commande est suivie par un seul conseiller.
- Une commande contient plusieurs produits et un produit figure dans plusieurs commandes.
- Une commande donne lieu à une seule facture.
- Un produit appartient à un seul type parmi Entretien, Cosmétique, Bien-être.
- La date de livraison est postérieure à la date de commande.

Passage du MCD au MLD :

- Relation 1,1 (Commande vers Facture) : la clé de la commande est portée en clé étrangère unique dans la facture.
- Relation 1,n (Client vers Commande, Conseiller vers Commande) : la clé de l'entité principale devient clé étrangère dans la commande.
- Relation n,n (Commande vers Produit) : création d'une table d'association `Contenir` portant les deux clés et l'attribut de la relation.

## Schéma relationnel

Les clés primaires sont soulignées par le préfixe `PK`, les clés étrangères par `FK`.

| Table | Colonnes |
| :--- | :--- |
| `Client` | PK `ID_Client`, Nom, Prenom, Adresse, Ville, Code_Postal, Email, Telephone |
| `Conseiller` | PK `ID_Conseiller`, Nom, Prenom |
| `Produit` | PK `ID_Produit`, Nom, Infos, Prix_Unitaire, Quantite_Stock, Type_Produit |
| `Commande` | PK `ID_Commande`, Date_Commande, Date_Livraison, Statut, FK `ID_Client`, FK `ID_Conseiller` |
| `Contenir` | PK (`ID_Commande`, `ID_Produit`), Quantite_Commandee |
| `Facture` | PK `ID_Facture`, FK `ID_Commande` (unique), Date_Facture, Prix_Total |

Toutes les relations sont en troisième forme normale : aucun attribut non clé ne dépend d'autre chose que d'une surclé, et il n'y a pas de dépendance transitive.

## Contraintes d'intégrité

La cohérence est garantie au niveau du schéma plutôt que laissée à l'application :

- **Clés étrangères** sur toutes les relations, avec `Contenir` qui relie commandes et produits.
- **Unicité** de l'email client, et de `ID_Commande` dans `Facture` pour imposer la relation un à un entre commande et facture.
- **Contraintes CHECK** sur les valeurs métier : prix unitaire strictement positif, stock et quantités positifs, total de facture positif.
- **Domaines fermés** via CHECK IN sur le type de produit (Entretien, Cosmétique, Bien-être) et le statut de commande (En attente, En cours, Livrée, Annulée).

## Requêtes d'analyse

Le script inclut cinq requêtes représentatives :

1. Commandes d'un client donné, jointes à son conseiller (`JOIN`).
2. Disponibilité du stock pour une commande, avec calcul du stock restant (colonne dérivée).
3. Montant total d'une commande (`SUM` avec `GROUP BY`).
4. Produits les plus vendus (`GROUP BY` puis `ORDER BY`).
5. Produits jamais vendus (sous-requête `NOT IN`).

## Exécution

Le script est autonome : il supprime les tables existantes, les recrée, insère un jeu de données et exécute les requêtes.

```bash
sqlite3 bodynature.db < schema.sql
```

Pour un affichage lisible des résultats en ligne de commande :

```sql
.headers on
.mode column
```

## Contenu du dépôt

```text
bodynature-sql/
  schema.sql   creation des tables, jeu de donnees, requetes d'analyse
  README.md
```

---

<sub>Projet universitaire (Master 1 MASS, Data Science). Le jeu de données est fictif et ne contient aucune donnée personnelle réelle.</sub>
