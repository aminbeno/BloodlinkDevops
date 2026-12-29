# BloodLink sur Azure

Cette première configuration décrit le groupe de ressources de développement en région West Europe. Le groupe organise les futures ressources. Aucun cluster AKS ni machine virtuelle n'est créé par cette configuration.

Depuis la racine du projet, initialiser le fournisseur et examiner la configuration.

~~~powershell
terraform -chdir=infra/terraform/azure init
terraform -chdir=infra/terraform/azure validate
terraform -chdir=infra/terraform/azure plan
~~~

Le plan nécessite un accès à un abonnement Azure actif. La configuration décrit aussi une démonstration du frontend dans Azure Container Apps. Elle utilise une image web publiée par GitHub Actions et prévoit de revenir à zéro réplique sans trafic. Le registre doit permettre le téléchargement de cette image par Azure.

Azure Container Apps ne valide pas le déploiement AKS demandé par le sujet. Les quotas AKS de l'abonnement doivent être résolus séparément. Vérifier le coût estimé avant tout `apply`. Les ressources réseau et les autres services peuvent entraîner des frais.

Conserver le fichier .terraform.lock.hcl dans Git. Les fichiers d'état et le répertoire .terraform sont exclus.
