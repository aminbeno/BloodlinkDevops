# Démonstration Kubernetes et CD

Le workflow GitHub Actions **BloodLink Kubernetes and CD demo** crée un cluster
kind temporaire sur le runner GitHub. Il construit la gateway BloodLink depuis
les sources et charge l'image dans le cluster. Aucun cluster Azure n'est créé.
Le manifeste utilise une image locale au cluster kind.

Un push sur `devops/kubernetes-cd-demo` modifiant ces fichiers lance la recette,
la production de démonstration et le rollback. Cette branche évite le pipeline
de livraison Azure de `devops/ci`.
Pour valider aussi la production de démonstration, ouvrir **Actions**, choisir
ce workflow, puis **Run workflow** sur la branche voulue et cocher
`production_demo`. Le namespace de production est isolé et temporaire.

Le script vérifie `/health` après déploiement. En production de démonstration,
il modifie la version déclarée dans le modèle du pod, vérifie la réponse HTTP,
effectue un `rollout undo`, puis vérifie la version restaurée et la réponse HTTP.
La durée mesurée inclut le rollout et le contrôle HTTP. Les résultats sont
archivés dans l'artefact `kubernetes-cd-demo`.

Les deux révisions utilisent la même image applicative. L'essai démontre le
retour arrière du modèle de déploiement. Il ne valide pas une production Azure.
La configuration de production Azure existante reste dans `infra/cd`.

Pour reproduire sur un cluster kind déjà disponible, construire et charger
l'image avant d'exécuter les scripts depuis la racine du dépôt.

~~~bash
docker build -f Dockerfile.service --build-arg SERVICE=api-gateway -t bloodlink-api-gateway:demo-v1 .
kind load docker-image bloodlink-api-gateway:demo-v1 --name bloodlink-ci
bash infra/kubernetes/demo/run-demo.sh staging
bash infra/kubernetes/demo/run-demo.sh production
~~~
