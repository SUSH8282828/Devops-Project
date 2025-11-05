pipeline {
  agent any

  options {
    skipDefaultCheckout(true)
    timestamps()
  }

  parameters {
    booleanParam(name: 'RUN_SONAR', defaultValue: false, description: 'Run SonarQube analysis')
    choice(name: 'DEPLOY_TARGET', choices: ['docker', 'local'], description: 'Deployment target for demo')
  }

  environment {
    MAVEN_HOME = tool name: 'Maven 3', type: 'maven'
    JAVA_HOME = tool name: 'JDK 17', type: 'jdk'
    PATH = "${JAVA_HOME}/bin:${MAVEN_HOME}/bin:${env.PATH}"
    APP_NAME = 'ci-demo'
  }

  stages {
    stage('Checkout') {
      steps {
        checkout scm
      }
    }

    stage('Build & Unit Tests') {
      steps {
        sh 'mvn -B -DskipTests=false clean verify'
      }
      post {
        always {
          junit 'target/surefire-reports/*.xml'
        }
      }
    }

    stage('SonarQube (optional)') {
      when { expression { return params.RUN_SONAR } }
      steps {
        withSonarQubeEnv('MySonar') {
          sh 'mvn -B sonar:sonar'
        }
      }
    }

    stage('Package') {
      steps {
        sh 'mvn -B -DskipTests package'
        archiveArtifacts artifacts: 'target/*.jar', fingerprint: true
      }
    }

    stage('Build Image (Docker)') {
      when { expression { params.DEPLOY_TARGET == 'docker' } }
      steps {
        sh 'docker version'
        sh 'docker build -t ci-demo:latest .'
      }
    }

    stage('Deploy') {
      steps {
        script {
          if (params.DEPLOY_TARGET == 'docker') {
            sh 'docker rm -f ci-demo || true'
            sh 'docker run -d --name ci-demo -p 8080:8080 ci-demo:latest'
          } else {
            sh 'bash -lc "./deploy-local.sh"'
          }
        }
      }
    }

    stage('Smoke Test') {
      steps {
        sh 'sleep 4 && curl -fsS http://localhost:8080/api/hello | tee smoke.txt'
        archiveArtifacts artifacts: 'smoke.txt', fingerprint: true
      }
    }
  }

  post {
    always {
      echo 'Pipeline finished.'
    }
  }
}
