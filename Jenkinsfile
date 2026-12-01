pipeline {
  agent {
    docker {
      image 'kishgi/maven-docker-agent:v1'
      args '--user root -v /var/run/docker.sock:/var/run/docker.sock'
      reuseNode true
    }
  }

  triggers {
    // Poll GitHub every 2 minutes for new commits (works behind VirtualBox NAT/LAN)
    pollSCM('H/2 * * * *')
  }

  environment {
    // Docker Hub Configuration
    DOCKER_HUB_USER = 'karthiktv005'
    DOCKER_HUB_REPO = 'karthiktv005/java_app'

    // GitHub Manifest Repository Configuration
    GITHUB_USER = '007karthiktv'
    GITHUB_REPO = 'java-app'
    GIT_APP_URL = "https://github.com/${GITHUB_USER}/${GITHUB_REPO}.git"

    // SonarQube Server URL on Windows Docker Desktop (port 9090)
    SONAR_URL = 'http://192.168.29.39:9090'
  }

  stages {
    stage('Clean Workspace') {
      steps {
        sh 'rm -rf target'
      }
    }

    stage('Checkout') {
      steps {
        git branch: 'main', url: "${GIT_APP_URL}"
      }
    }

    stage('Build and Test') {
      steps {
        sh 'mvn clean package'
      }
    }

    stage('Static Code Analysis') {
      steps {
        withSonarQubeEnv('sonarqube') {
          withCredentials([string(credentialsId: 'sonarqube', variable: 'SONAR_AUTH_TOKEN')]) {
            sh 'mvn org.sonarsource.scanner.maven:sonar-maven-plugin:sonar -Dsonar.token=$SONAR_AUTH_TOKEN -Dsonar.host.url=${SONAR_URL}'
          }
        }
      }
    }

    stage('Quality Gate') {
      steps {
        timeout(time: 5, unit: 'MINUTES') {
          waitForQualityGate abortPipeline: true
        }
      }
    }

    stage('Build Docker Image') {
      environment {
        DOCKER_IMAGE = "${DOCKER_HUB_REPO}:${BUILD_NUMBER}"
      }
      steps {
        sh '''
          if [ "$(docker --version | grep -c '27\\|28')" -eq 0 ]; then
            echo "Upgrading Docker CLI to match host daemon..."
            curl -fsSL https://download.docker.com/linux/static/stable/x86_64/docker-27.1.1.tgz | tar -xz -C /usr/local/bin --strip-components=1 docker/docker
            chmod +x /usr/local/bin/docker
          fi
          docker build -t ${DOCKER_IMAGE} .
        '''
      }
    }

    stage('Push to Docker Hub') {
      environment {
        DOCKER_IMAGE = "${DOCKER_HUB_REPO}:${BUILD_NUMBER}"
      }
      steps {
        withCredentials([usernamePassword(credentialsId: 'dockerhub', usernameVariable: 'DOCKER_USER', passwordVariable: 'DOCKER_PASS')]) {
          sh '''
            echo "$DOCKER_PASS" | docker login -u "$DOCKER_USER" --password-stdin
            docker push ${DOCKER_IMAGE}
            docker tag ${DOCKER_IMAGE} ${DOCKER_HUB_REPO}:latest
            docker push ${DOCKER_HUB_REPO}:latest
            docker logout
          '''
        }
      }
    }

    stage('Update Deployment Manifest') {
      steps {
        withCredentials([string(credentialsId: 'github-pat', variable: 'GITHUB_TOKEN')]) {
          sh '''
            rm -rf ${GITHUB_REPO}
            git clone https://${GITHUB_TOKEN}@github.com/${GITHUB_USER}/${GITHUB_REPO}.git
            cd ${GITHUB_REPO}
            git config user.email "manvi.karthik005@gmail.com"
            git config user.name "${GITHUB_USER}"
            sed -i "s|image: *${DOCKER_HUB_REPO}:.*|image: ${DOCKER_HUB_REPO}:${BUILD_NUMBER}|" manifests/deployment.yaml
            git add manifests/deployment.yaml
            git commit -m "Update deployment image to karthiktv005/java_app:${BUILD_NUMBER} [skip ci]" || echo "No changes to commit"
            git push https://${GITHUB_TOKEN}@github.com/${GITHUB_USER}/${GITHUB_REPO}.git HEAD:main
          '''
        }
      }
    }
  }
}
