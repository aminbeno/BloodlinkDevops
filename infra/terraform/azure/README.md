# BloodLink sur Azure

Cette première configuration décrit le groupe de ressources de développement en région West Europe. Le groupe organise les futures ressources. Aucun cluster AKS ni machine virtuelle n'est créé par cette configuration.

Depuis la racine du projet, initialiser le fournisseur et examiner la configuration.

~~~powershell
terraform -chdir=infra/terraform/azure init
terraform -chdir=infra/terraform/azure validate
terraform -chdir=infra/terraform/azure plan
~~~

Le plan nécessite un accès à un abonnement Azure actif. La démonstration du frontend utilise Azure Container Apps en France Central, région autorisée par l'abonnement étudiant. Le groupe de ressources reste en West Europe. L'image web est publiée par GitHub Actions et la configuration prévoit de revenir à zéro réplique sans trafic.

Après déploiement, `terraform -chdir=infra/terraform/azure output -raw web_url` affiche l'URL de BloodLink.

Azure Container Apps ne valide pas le déploiement AKS demandé par le sujet. Les quotas AKS de l'abonnement doivent être résolus séparément. Vérifier le coût estimé avant tout `apply`. Les ressources réseau et les autres services peuvent entraîner des frais.

Conserver le fichier .terraform.lock.hcl dans Git. Les fichiers d'état et le répertoire .terraform sont exclus.
