# Guide Power BI

## Ouvrir le rapport

Le rapport est versionné au format projet : ouvrir [`bi/dashboards/MTI.pbip`](../../bi/dashboards/MTI.pbip). Le dépôt ne contient aucune donnée. Après un clonage, les pages sont donc vides jusqu’à la première actualisation.

Le fichier `MTI.pbix` contient les données et s’ouvre sans SQL Server. Il n’est pas dans Git : l’équipe se le transmet directement.

## Actualiser les données

1. Vérifier que `DW_MoroccanTalent` est chargée et validée.
2. Si le serveur n’est pas `localhost` : `Transformer les données > Modifier les paramètres`, puis changer `Serveur` et `Base`.
3. Autoriser le certificat local. SQL Server utilise un certificat autosigné, que Power BI refuse par défaut. Exécuter une fois cette commande, puis redémarrer Power BI :

```powershell
[Environment]::SetEnvironmentVariable('PBI_SQL_TRUSTED_SERVERS','localhost','User')
```

4. Cliquer sur `Actualiser` et choisir l’authentification Windows.

La connexion reste chiffrée. Ne pas accepter la proposition de connexion non chiffrée. Pour un serveur distant, installer un certificat reconnu plutôt que d’utiliser cette variable.

## Utiliser les pages

| Page | Question |
|---|---|
| Overview | Combien de joueurs, où et à quel poste ? |
| Player Performance | Qui joue, marque et fait marquer ? |
| Market Intelligence | Combien valent les joueurs et qui progresse ? |
| Player Profile | Que sait-on d’un joueur précis ? |

- Clic droit sur un joueur, `Extraire > Profil du joueur`, ouvre sa fiche. Le bouton Retour ramène à la page d’origine.
- `Réinitialiser` efface les filtres. Dans Power BI Desktop, les boutons demandent `Ctrl` + clic.
- Un tiret signifie « donnée absente », pas zéro.

## Contrôler les KPI

Ouvrir `MTI.pbip` ou `MTI.pbix`, puis :

```powershell
python -X utf8 bi\validation\recette_kpi.py
```

Attendu : `165 PASS / 165`.

Modèle : [`bi/semantic_model`](../../bi/semantic_model/README.md). Définition des KPI : [`bi/dax`](../../bi/dax/README.md).
