# CSIT 314 Final – Kubernetes Deployment

Spring Boot "Hello World" app connected to MySQL, built by Jenkins, pushed to Nexus, and deployed on Minikube.

GitHub: https://github.com/harryzayas8-prog/csit314-final

## Prerequisites
- Docker Desktop, Minikube, kubectl, JDK 17, Maven, Git (macOS: `brew install minikube kubectl maven openjdk@17`)

## Quick start
Starts Minikube, builds the webapp image, applies every YAML in order, waits for rollouts, and prints ConfigMaps, Deployments, Services, PV/PVC and the app response.

## Files
| File | Purpose |
|---|---|
| `k8s/jenkins-deployment.yaml` | Jenkins Deployment + PVC + NodePort service (30080) |
| `k8s/nexus-deployment.yaml` | Nexus Deployment + PVC + NodePort service (30081) |
| `k8s/mysql-deployment.yaml` | MySQL 8.4 Deployment + headless service `mysql` |
| `k8s/mysql-configmap.yaml` | MySQL database, user and passwords |
| `k8s/webapp-deployment.yaml` | Spring Boot webapp Deployment (image `hello-webapp:1.0`) |
| `k8s/pv.yaml` | 2Gi hostPath PersistentVolume for MySQL |
| `k8s/pvc.yaml` | 2Gi PersistentVolumeClaim bound to the PV |
| `k8s/service.yaml` | NodePort service for the webapp (30090) |
| `Jenkinsfile` | Checkout → Build JAR → Push to Nexus |
| `deploy.sh` | Starts Minikube and deploys everything |
| `Dockerfile` | Packages the JAR into an image |

## Images
- `jenkins/jenkins:lts-jdk17`
- `sonatype/nexus3:latest`
- `mysql:8.4`
- `hello-webapp:1.0` (built locally: `minikube image build -t hello-webapp:1.0 .`)

## Apply and verify commands (in order)
| YAML | Apply | Verify |
|---|---|---|
| pv.yaml | `kubectl apply -f k8s/pv.yaml` | `kubectl get pv` |
| pvc.yaml | `kubectl apply -f k8s/pvc.yaml` | `kubectl get pvc` (STATUS Bound) |
| mysql-configmap.yaml | `kubectl apply -f k8s/mysql-configmap.yaml` | `kubectl get configmap mysql-config`, `kubectl describe configmap mysql-config` |
| mysql-deployment.yaml | `kubectl apply -f k8s/mysql-deployment.yaml` | `kubectl get pods -l app=mysql`, `kubectl logs deploy/mysql` |
| nexus-deployment.yaml | `kubectl apply -f k8s/nexus-deployment.yaml` | `kubectl get pods -l app=nexus`, `kubectl logs deploy/nexus` |
| jenkins-deployment.yaml | `kubectl apply -f k8s/jenkins-deployment.yaml` | `kubectl get pods -l app=jenkins`, `kubectl logs deploy/jenkins` |
| webapp-deployment.yaml | `kubectl apply -f k8s/webapp-deployment.yaml` | `kubectl get pods -l app=webapp`, `kubectl logs deploy/webapp` |
| service.yaml | `kubectl apply -f k8s/service.yaml` | `kubectl get svc webapp`, `curl $(minikube service webapp --url)` |

## URLs
- Webapp: `minikube service webapp --url` (port 30090) → `Hello World! Connected to MySQL ...`
- Jenkins: `minikube service jenkins --url` (port 30080). First password: `kubectl exec deploy/jenkins -- cat /var/jenkins_home/secrets/initialAdminPassword`
- Nexus: `minikube service nexus --url` (port 30081). First password: `kubectl exec deploy/nexus -- cat /nexus-data/admin.password`

## Jenkins setup
1. Manage Jenkins → Tools → Maven installation named `maven3` (install automatically).
2. Manage Jenkins → Credentials → add Username/Password with ID `nexus-creds` (Nexus admin login).
3. New Item → Pipeline → "Pipeline script from SCM" → Git → this repo → branch `*/main` → Script Path `Jenkinsfile`.
4. Build Now. The JAR is uploaded to Nexus `maven-snapshots`.

## Nexus setup
- Log in as `admin`, set a new password, and **disable anonymous access** (Settings → Security → Anonymous Access); otherwise Maven deploys get 403.

## Notes
- The MySQL password is stored in a ConfigMap because the assignment asks for one; in production it belongs in a Kubernetes Secret.
- The app reads `DB_HOST`, `DB_NAME`, `DB_USER` and `DB_PASSWORD` from the environment (see `application.properties`).
