#!/bin/bash
set -e
cd "$(dirname "$0")"

echo "=== 1. Start Minikube ==="
if minikube status | grep -q "host: Running"; then
  echo "Minikube already running"
else
  minikube start --driver=vfkit --memory=6144 --cpus=4
fi

echo "=== 2. Build webapp image ==="
mvn -q clean package -DskipTests
minikube image build -t hello-webapp:1.0 .

echo "=== 3. Deploy everything ==="
kubectl apply -f k8s/pv.yaml
kubectl apply -f k8s/pvc.yaml
kubectl apply -f k8s/mysql-configmap.yaml
kubectl apply -f k8s/mysql-deployment.yaml
kubectl apply -f k8s/nexus-deployment.yaml
kubectl apply -f k8s/jenkins-deployment.yaml
kubectl apply -f k8s/webapp-deployment.yaml
kubectl apply -f k8s/service.yaml

echo "=== 4. Wait for deployments ==="
for d in mysql jenkins nexus webapp; do
  kubectl rollout status deploy/$d --timeout=300s
done

echo "=== 5. Check ConfigMaps, Deployments, Services ==="
kubectl get configmaps
kubectl get deployments
kubectl get services
kubectl get pv,pvc

echo "=== 6. App check ==="
sleep 15
WEBAPP_URL=$(minikube service webapp --url)
curl -s "$WEBAPP_URL"
echo
echo "Jenkins URL:"
minikube service jenkins --url
echo "Nexus URL:"
minikube service nexus --url
echo "=== Done ==="
