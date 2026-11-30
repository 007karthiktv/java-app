# GitOps-Driven Java Application Delivery Platform

A complete, production-grade, end-to-end CI/CD and GitOps delivery pipeline for a Java Spring Boot web application, automating everything from source code commit to Kubernetes cluster reconciliation.

---

## 1. Project Title

**GitOps-Driven Java Application Delivery Platform**  
*Automated Continuous Integration and Continuous Delivery using Jenkins, SonarQube, Docker, Argo CD, and Kubernetes (Minikube).*

---

## 2. Project Overview

This project demonstrates a production-style DevOps delivery lifecycle. Whenever a developer pushes application code to GitHub:
1. **Jenkins** automatically triggers a declarative multi-stage pipeline.
2. The code is compiled, tested with **JUnit 5**, and packaged using **Maven**.
3. **SonarQube** performs static code analysis, and Jenkins enforces a strict **Quality Gate**.
4. A lightweight container image is built using **Docker** and published to **Docker Hub** with dynamic build-number tags (`karthiktv005/java_app:${BUILD_NUMBER}`).
5. Jenkins updates the Kubernetes deployment manifest in the Git repository with the newly published image tag using `[skip ci]` to prevent infinite loops.
6. **Argo CD** detects the Git manifest update and automatically synchronizes the desired state to a **Minikube Kubernetes cluster**, applying automated self-healing and zero-downtime rolling updates.

---

## 3. Project Objectives

- **Automated Quality & Verification:** Ensure that every commit passes unit tests and static code analysis before an artifact is created.
- **Immutable Container Artifacts:** Containerize the Spring Boot application using a hardened runtime image (`eclipse-temurin:11-jre-alpine`) and tag artifacts uniquely per build.
- **True GitOps Delivery:** Maintain the Git repository as the single source of truth for all Kubernetes deployment manifests.
- **Automated Cluster Synchronization:** Leverage Argo CD for automated reconciliation, drift detection, and self-healing.
- **Cross-Environment Compatibility:** Seamlessly connect Windows (IDE & Docker Desktop), WSL2 Ubuntu (Minikube & Argo CD), and virtualized CI/CD servers.

---

## 4. Architecture Diagram

```mermaid
flowchart TD
    subgraph Developer_Workstation["1. Development"]
        DEV["Developer"] -->|"git push origin main"| GITHUB["GitHub Repository<br/>(007karthiktv/java-app)"]
    end

    subgraph CI_Pipeline["2. Continuous Integration (Jenkins)"]
        GITHUB -->|"Webhook Trigger"| JNK_CO["Stage 1 & 2: Clean & Checkout"]
        JNK_CO --> JNK_BUILD["Stage 3: Maven Build & Unit Tests<br/>(mvn clean package)"]
        JNK_BUILD --> JNK_SONAR["Stage 4: SonarQube Analysis<br/>(mvn sonar:sonar on :9090)"]
        JNK_SONAR --> JNK_QG{"Stage 5: Quality Gate<br/>(waitForQualityGate)"}
        
        JNK_QG -->|"Failed"| FAIL["Abort Pipeline"]
        JNK_QG -->|"Passed"| JNK_DOCKER["Stage 6: Docker Build<br/>(karthiktv005/java_app:BUILD_NUMBER)"]
        JNK_DOCKER --> JNK_PUSH["Stage 7: Push to Docker Hub"]
    end

    subgraph Artifact_Registry["3. Container Registry"]
        JNK_PUSH -->|"docker push"| DH["Docker Hub<br/>(karthiktv005/java_app)"]
    end

    subgraph GitOps_Manifest_Update["4. GitOps Synchronization"]
        JNK_PUSH --> JNK_MANIFEST["Stage 8: Update deployment.yaml<br/>(sed regex & commit [skip ci])"]
        JNK_MANIFEST -->|"git push"| GITHUB
    end

    subgraph CD_Reconciliation["5. Continuous Delivery (Argo CD & Minikube)"]
        GITHUB -.->|"Polls main branch every 3m"| ARGO["Argo CD Controller<br/>(namespace: argocd)"]
        ARGO -->|"Detects Git Diff"| SYNC["Automated Sync & Prune"]
        SYNC -->|"Reconciles Desired State"| K8S_DEP["Kubernetes Deployment<br/>(Rolling Update 2 Replicas)"]
        SYNC -->|"Maintains Routing"| K8S_SVC["Kubernetes Service<br/>(NodePort 30080:8080)"]
        DH -.->|"Pulls Image"| K8S_DEP
    end

    subgraph End_User["6. Application Access"]
        BROWSER["Web Browser"] -->|"http://localhost:30080"| K8S_SVC
    end
```

---

## 5. Technology Stack

| Layer | Tool / Technology | Version / Base | Purpose |
| :--- | :--- | :--- | :--- |
| **Language & Framework** | Java & Spring Boot | JDK 11 / Spring Boot 2.2.4 | Web MVC application |
| **Build & Test** | Apache Maven & JUnit 5 | Maven 3.9+ / JUnit Jupiter | Dependency management and unit test suite |
| **Code Quality** | SonarQube | 10.4.1 Community (Docker) | Static code analysis and Quality Gate |
| **Containerization** | Docker | Docker Desktop 28+ | Image creation and local container execution |
| **Base Image** | Eclipse Temurin | `eclipse-temurin:11-jre-alpine` | Minimal, secure Alpine runtime |
| **Container Registry** | Docker Hub | `karthiktv005/java_app` | Public container image repository |
| **CI Automation** | Jenkins | Declarative Pipeline | 9-stage build, test, scan, and deploy pipeline |
| **Build Agent** | Docker in Docker | `kishgi/maven-docker-agent:v1` | Isolated agent with Maven, Git, and Docker CLI |
| **Orchestration** | Kubernetes (Minikube) | Minikube v1.38+ / v1.39 | Local multi-node cluster environment |
| **GitOps Operator** | Argo CD | v2.x (inside Minikube) | Declarative GitOps continuous delivery |
| **Version Control** | Git & GitHub | `007karthiktv/java-app` | Monorepo for application code and manifests |

---

## 6. Project Directory Structure

```
java-app/
├── .gitignore                         # Git exclusion rules
├── pom.xml                            # Maven project definition and Sonar properties
├── Dockerfile                         # Application container image definition
├── Jenkinsfile                        # Declarative 9-stage CI/CD pipeline
├── README.md                          # Technical project documentation
│
├── src/                               # Application source code
│   ├── main/
│   │   ├── java/com/kishgi/
│   │   │   └── StartApplication.java  # Spring Boot main controller (@SpringBootApplication)
│   │   └── resources/
│   │       ├── templates/
│   │       │   └── index.html         # Thymeleaf presentation template
│   │       └── static/css/
│   │           └── main.css           # Styling assets
│   └── test/
│       └── java/com/kishgi/
│           └── StartApplicationTests.java # JUnit 5 context loading test suite
│
├── manifests/                         # Kubernetes GitOps deployment state
│   ├── deployment.yaml                # Deployment (2 replicas, probes, resource limits)
│   └── service.yaml                   # NodePort service (Port 8080 exposed on 30080)
│
├── argo-cd/                           # Argo CD declarative configuration
│   └── application.yaml               # Argo CD Application Custom Resource
│
├── docker-agent/                      # Jenkins build agent container spec
│   └── Dockerfile                     # Custom agent image with Maven, Git, and Docker CLI
│
└── images/                            # Dashboard screenshots and diagrams
    ├── argo-cd.png
    ├── dockerhub.png
    ├── jenkins.png
    ├── project-structure.png
    └── sonarqube.png
```

---

## 7. Application Architecture and Workflow

The application is a lightweight Spring Boot MVC application:
- **Routing:** HTTP `GET /` handled by `StartApplication.java`.
- **View Engine:** Thymeleaf renders `index.html` displaying dynamic deployment and build messages.
- **Health Verification:** Spring container context initialization is tested via `StartApplicationTests.java`.
- **Kubernetes Probes:** Liveness (`initialDelaySeconds: 30s`) and readiness (`initialDelaySeconds: 20s`) probes continually poll `/` on port `8080`.

---

## 8. Prerequisites

Ensure the following tools and accounts are prepared:
- **Development OS:** Windows 10/11 with WSL2 enabled.
- **Java:** JDK 11 or JDK 17 installed locally.
- **Maven:** Version 3.8+ or 3.9+.
- **Docker:** Docker Desktop running on Windows with WSL2 integration.
- **Minikube & Kubectl:** Installed and configured inside WSL2 Ubuntu.
- **Jenkins:** Jenkins LTS installed on an Ubuntu VM or Docker host.
- **Accounts:**
  - GitHub account (`007karthiktv`).
  - Docker Hub account (`karthiktv005`).

---

## 9. Local Java and Maven Setup

### Verify Local Toolchains
```bash
# Verify Java version
java -version

# Verify Maven version
mvn -version
```

### Build and Run Unit Tests Locally
```bash
# Navigate to the project root
cd project1/java-app

# Compile and execute JUnit 5 tests
mvn clean test

# Package executable JAR (skipping tests if needed)
mvn clean package
```
The output JAR is generated at `target/java-app.jar`.

---

## 10. Docker Image Building and Execution

### Build the Image
```bash
# Build the application image using Dockerfile
docker build -t java-app:test .
```

### Run and Test Container Locally
```bash
# Run container in background mapping port 8085 to 8080
docker run -d --name test-app -p 8085:8080 java-app:test

# Verify application response
curl http://localhost:8085

# Stop and remove container
docker stop test-app && docker rm test-app
```

---

## 11. Docker Hub Configuration

To allow Jenkins and your local workstation to push images to Docker Hub:
1. Log in via CLI:
   ```bash
   docker login -u karthiktv005
   ```
2. Tag the image with your Docker Hub repository:
   ```bash
   docker tag java-app:test karthiktv005/java_app:test
   ```
3. Push the image:
   ```bash
   docker push karthiktv005/java_app:test
   ```

---

## 12. Jenkins Installation and Configuration

### Required Jenkins Plugins
Install the following plugins via **Manage Jenkins** → **Plugins** → **Available plugins**:
1. **Pipeline** (Workflow Aggregator)
2. **Git Plugin**
3. **Docker Pipeline**
4. **SonarQube Scanner for Jenkins** (Plugin ID: `sonar`)
5. **Credentials Binding Plugin**

### Required Jenkins Credentials
Store these in **Manage Jenkins** → **Credentials** → **System** → **Global credentials**:

| Credential ID | Kind | Secret / Username | Description |
| :--- | :--- | :--- | :--- |
| `docker-cred` | Username with password | `karthiktv005` + Password/Token | Docker Hub Registry authentication |
| `sonarqube` | Secret text | SonarQube Global User Token | Authenticates `mvn sonar:sonar` |
| `github` | Secret text | GitHub Personal Access Token (PAT) | Allows committing to `007karthiktv/java-app` |

---

## 13. Jenkins Declarative Pipeline Explanation

The pipeline defined in `Jenkinsfile` runs inside an isolated Docker agent container (`kishgi/maven-docker-agent:v1`) that shares the host's `/var/run/docker.sock`. This enables the pipeline to execute Maven, Git, and Docker commands without requiring toolchain installations directly on the Jenkins controller.

Pipeline configuration variables:
```groovy
environment {
    DOCKER_HUB_USER = 'karthiktv005'
    DOCKER_HUB_REPO = 'karthiktv005/java_app'
    GITHUB_USER     = '007karthiktv'
    GITHUB_REPO     = 'java-app'
    GIT_APP_URL     = "https://github.com/${GITHUB_USER}/${GITHUB_REPO}.git"
    SONAR_URL       = 'http://192.168.29.39:9090'
}
```

---

## 14. Nine Pipeline Stages and Their Responsibilities

1. **Clean Workspace:** Runs `sh 'rm -rf target'` to prevent stale artifacts across builds.
2. **Checkout:** Clones the latest commit from `GIT_APP_URL` on branch `main`.
3. **Build and Test:** Runs `mvn clean package` to compile source code and execute all JUnit tests.
4. **Static Code Analysis:** Analyzes code quality using `mvn sonar:sonar` authenticated with `SONAR_AUTH_TOKEN`.
5. **Quality Gate:** Uses `waitForQualityGate abortPipeline: true` with a 2-minute safety timeout to halt broken builds.
6. **Build Docker Image:** Builds `karthiktv005/java_app:${BUILD_NUMBER}` from the updated `Dockerfile`.
7. **Push to Docker Hub:** Authenticates via `docker-cred` and pushes both `${BUILD_NUMBER}` and `latest`.
8. **Update Deployment Manifest:** Clones the deployment repository, executes a regex `sed` replacement updating `image: karthiktv005/java_app:${BUILD_NUMBER}` in `manifests/deployment.yaml`, and commits with `[skip ci]`.
9. **Push to GitHub:** Pushes the updated manifest to `HEAD:main` to trigger Argo CD.

---

## 15. SonarQube Docker Setup and Jenkins Integration

### SonarQube Container Setup
SonarQube runs inside a Docker container mapped to host port 9090:
```bash
docker run -d --name sonarqube -p 9090:9000 sonarqube:10.4.1-community
```
Access the dashboard at `http://localhost:9090` (Default credentials: `admin` / `admin`).

### Jenkins System Configuration
In Jenkins (**Manage Jenkins** → **System** → **SonarQube installations**):
- **Name:** `SonarQube`
- **Server URL:** `http://192.168.29.39:9090`
- **Server authentication token:** Select credential `sonarqube`.

---

## 16. SonarQube Quality Gate and Webhook Configuration

To allow `waitForQualityGate` to receive instant analysis status:
1. Open the SonarQube UI (`http://localhost:9090`).
2. Go to **Administration** → **Configuration** → **Webhooks** → **Create**.
3. Configure the webhook:
   - **Name:** `Jenkins Webhook`
   - **URL:** `http://<JENKINS_HOST_IP>:8080/sonarqube-webhook/`
4. When `mvn sonar:sonar` finishes, SonarQube computes Quality Gate metrics and notifies Jenkins over this webhook.

---

## 17. Kubernetes Setup Using Minikube

Start and verify Minikube in WSL2 Ubuntu:
```bash
# Start Minikube with the Docker driver
minikube start --driver=docker

# Verify cluster status
minikube status

# Verify kubectl connectivity
kubectl cluster-info
```

---

## 18. Kubernetes Deployment and Service Explanation

The manifests in `manifests/` declare the complete cluster state:

### Deployment (`manifests/deployment.yaml`)
- **Replicas:** 2 pods for high availability.
- **Image:** `karthiktv005/java_app:test` (dynamically updated by Jenkins with build numbers).
- **Resource Limits:** Requests `200m` CPU / `256Mi` RAM; Limits `500m` CPU / `512Mi` RAM.
- **Health Probes:** Liveness and readiness HTTP probes on port `8080` path `/`.

### Service (`manifests/service.yaml`)
- **Type:** `NodePort`
- **Port:** `8080` (cluster-internal), mapped to `targetPort: 8080` on pods.
- **NodePort:** `30080` (accessible from host or via `minikube service`).

### Apply Manifests Manually (for testing):
```bash
kubectl apply -f manifests/
kubectl get pods -l app=java-app
kubectl get services java-app-service
```

---

## 19. Argo CD Installation and Configuration

Argo CD runs in the `argocd` namespace in Minikube.

### Verify Argo CD Installation
```bash
kubectl get pods -n argocd
```

### Access Argo CD UI
```bash
# Expose the server via Minikube service
minikube service argocd-server -n argocd

# Retrieve initial admin password
kubectl -n argocd get secret argocd-initial-admin-secret -o jsonpath="{.data.password}" | base64 -d
```

### Apply the GitOps Application Manifest
```bash
kubectl apply -f argo-cd/application.yaml
```

---

## 20. GitOps Workflow

GitOps ensures that **Git is the single source of truth** for cluster state:
1. Developers never touch `kubectl apply` directly in production.
2. All deployment changes are represented as commits to `manifests/deployment.yaml`.
3. Argo CD continuously reconciles the cluster state to match the commit history of the repository.

---

## 21. How Jenkins Updates Kubernetes Deployment Manifests

In stage 8 of `Jenkinsfile`, Jenkins runs:
```bash
sed -i -E "s|(image: *karthiktv005/java_app:).*|\1${BUILD_NUMBER}|" manifests/deployment.yaml
git add manifests/deployment.yaml
git commit -m "Update deployment image to karthiktv005/java_app:${BUILD_NUMBER} [skip ci]"
git push https://${GITHUB_TOKEN}@github.com/${GITHUB_USER}/${GITHUB_REPO}.git HEAD:main
```
- **Regex Robustness:** Updates whatever tag currently exists in `deployment.yaml`.
- **CI Loop Prevention:** Appends `[skip ci]` to ensure Jenkins does not trigger another build.

---

## 22. How Argo CD Synchronizes Changes

The Argo CD `Application` specification tracks:
- **Repository:** `https://github.com/007karthiktv/java-app.git`
- **Revision:** `main`
- **Path:** `manifests`

Every 3 minutes (or instantly upon receiving a GitHub webhook), Argo CD:
1. Pulls the latest Git revision from `main`.
2. Compares the Git manifests with live Kubernetes cluster objects.
3. Detects image tag changes (e.g., from `19` to `20`).
4. Executes a rolling update in Kubernetes without downtime.

---

## 23. Self-Healing and Configuration Drift

The application manifest enables automated self-healing and pruning:
```yaml
syncPolicy:
  automated:
    prune: true
    selfHeal: true
```
- **Configuration Drift:** If an engineer manually alters the cluster (e.g. `kubectl scale deployment java-app --replicas=5`), Argo CD detects the deviation and automatically scales it back to 2 replicas within seconds.
- **Pruning:** If a Kubernetes resource file is deleted from the `manifests/` folder in Git, Argo CD immediately removes that resource from the cluster.

---

## 24. Troubleshooting Common Errors

| Error | Root Cause | Solution |
| :--- | :--- | :--- |
| `dial tcp: connection refused` on SonarQube | Wrong IP or port in Jenkinsfile | Ensure SonarQube port is `9090` and the IP is your reachable Windows host IP (`192.168.29.39`). |
| `No SonarQube server configuration found in pipeline context` | Missing `withSonarQubeEnv` wrapper | Wrap `mvn sonar:sonar` with `withSonarQubeEnv('SonarQube')` matching the name in Jenkins settings. |
| `waitForQualityGate` times out after 2 minutes | Missing SonarQube webhook | Add `http://<JENKINS_IP>:8080/sonarqube-webhook/` in SonarQube Webhook settings. |
| `ErrImagePull` / `ImagePullBackOff` | Image not found on Docker Hub | Ensure Jenkins pushed the tagged image, or run `docker push karthiktv005/java_app:<TAG>`. |
| Recursive Jenkins build loop | Commit without `[skip ci]` | Ensure the Git commit message in Stage 8 contains `[skip ci]`. |
| Argo CD shows `ComparisonError` | Private repo without credentials | For private GitHub repositories, add credentials via `argocd repo add`. |

---

## 25. Project Validation Checklist

- [x] Java application compiles cleanly (`mvn clean compile`).
- [x] JUnit 5 tests pass (`mvn clean test`).
- [x] Dockerfile builds with active Alpine runtime (`eclipse-temurin:11-jre-alpine`).
- [x] Container executes locally and serves HTTP on port 8080.
- [x] Kubernetes Deployment and Service manifests pass `kubectl apply --dry-run=client`.
- [x] Argo CD Application manifest validates against live Minikube cluster (`--dry-run=server`).
- [x] Jenkinsfile includes 9 declarative stages with Quality Gate and Docker publishing.
- [x] Jenkins manifest update regex dynamically replaces image tags with `[skip ci]`.
- [x] Local Git remote origin targets `https://github.com/007karthiktv/java-app.git`.

---

## 26. Screenshots to Capture

When submitting or showcasing this project in your portfolio, capture and include screenshots of:
1. **Jenkins Pipeline:** Showing all 9 stages green (`Checkout` through `Update Deployment Manifest`).
2. **SonarQube Dashboard:** Displaying clean Quality Gate status, security rating, and code metrics on `http://localhost:9090`.
3. **Docker Hub:** Showing published image tags (`karthiktv005/java_app:latest` and build numbers).
4. **GitHub Commit History:** Showing automated commits made by Jenkins with `[skip ci]`.
5. **Argo CD Dashboard:** Showing `java-app` in `Healthy` and `Synced` status with connected Kubernetes trees.
6. **Running Application:** Browser window displaying `http://localhost:30080` rendered with the Thymeleaf template.

---

## 27. Future Improvements

- **Helm Packaging:** Package the Kubernetes manifests into a versioned Helm chart for configurable environment deployments (dev/staging/prod).
- **Secret Management:** Integrate HashiCorp Vault or Sealed Secrets for handling database or API keys.
- **Code Coverage Quality Gate:** Add `jacoco-maven-plugin` to enforce minimum 80% line coverage thresholds in SonarQube.
- **Slack/Discord Notifications:** Add pipeline failure alerts using Jenkins post-action webhook notifications.
