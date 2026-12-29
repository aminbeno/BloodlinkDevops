# Livraison BloodLink

Sur chaque push vers `devops/ci`, GitHub Actions installe les dépendances, lance ESLint, compile et exécute les tests. Les rapports de couverture sont archivés. Les images sont publiées avec le SHA du commit après la réussite de ces contrôles.

## Recette automatique

La tâche Windows BloodLink-Staging-CD interroge toutes les cinq minutes la dernière exécution réussie et déploie son image web sur Azure Container Apps avec Terraform. Elle fonctionne pendant la session Windows de l'utilisateur connecté à Azure. Elle nécessite Terraform, Azure CLI et le dossier Terraform de recette déjà initialisé avec son état local.

Pour installer ou réinstaller la tâche depuis la racine du projet

~~~powershell
./infra/cd/install-task.ps1
~~~

Pour consulter son état

~~~powershell
Get-ScheduledTask -TaskName BloodLink-Staging-CD
Get-ScheduledTaskInfo -TaskName BloodLink-Staging-CD
~~~

## Production de démonstration

Après validation de la recette, lancer la commande suivante. Terraform présente le plan et demande confirmation avant de créer ou modifier l'application de production.

~~~powershell
./infra/cd/deploy-production.ps1 -ApproveProduction
~~~

La production utilise une application distincte dans l'environnement Container Apps existant. Les ressources Azure peuvent entraîner des frais. L'URL est disponible avec

~~~powershell
terraform -chdir=infra/terraform/azure-production output -raw web_url
~~~

## Retour arrière

Choisir le SHA complet d'une image déjà publiée. La commande affiche le plan, demande confirmation et mesure sa durée. Un retour arrière en recette suspend les déploiements automatiques jusqu'à la reprise.

~~~powershell
./infra/cd/rollback.ps1 -Environment staging -Revision <SHA_COMPLET>
./infra/cd/resume-staging.ps1
./infra/cd/rollback.ps1 -Environment production -Revision <SHA_COMPLET> -ApproveProduction
~~~

Les états Terraform et le suivi local des versions restent sur cette machine. Conserver les fichiers de verrouillage Terraform dans Git. Le déploiement porte sur le frontend de démonstration. Les microservices et Kubernetes restent hors de ce déploiement Azure Container Apps.
