pipeline {
    agent any

    environment {
        // Your actual Docker Hub username
        DOCKER_HUB_USER = 'bus57790'
        IMAGE_NAME      = 'mario-app'
        IMAGE_TAG       = "${BUILD_NUMBER}"
        
        // If your Dockerfile is in a subfolder, set its path here (e.g., 'mario' or 'app')
        // Leave as '.' if Dockerfile is directly in the root directory
        BUILD_DIR       = '.'
    }

    stages {
        stage('Checkout Source Code') {
            steps {
                checkout scm
            }
        }

        stage('Build Docker Image') {
            steps {
                script {
                    // Verifies Dockerfile exists before attempting to build
                    if (!fileExists("${BUILD_DIR}/Dockerfile")) {
                        error "BUILD ERROR: Dockerfile not found at path '${BUILD_DIR}/Dockerfile'. Ensure Dockerfile is committed to your repository."
                    }
                }
                sh "docker build -t ${DOCKER_HUB_USER}/${IMAGE_NAME}:${IMAGE_TAG} ${BUILD_DIR}"
                sh "docker tag ${DOCKER_HUB_USER}/${IMAGE_NAME}:${IMAGE_TAG} ${DOCKER_HUB_USER}/${IMAGE_NAME}:latest"
            }
        }

        stage('Push to Docker Hub') {
            steps {
                withCredentials([usernamePassword(credentialsId: 'docker-hub-credentials', usernameVariable: 'USER', passwordVariable: 'PASS')]) {
                    sh "echo \$PASS | docker login -u \$USER --password-stdin"
                    sh "docker push ${DOCKER_HUB_USER}/${IMAGE_NAME}:${IMAGE_TAG}"
                    sh "docker push ${DOCKER_HUB_USER}/${IMAGE_NAME}:latest"
                }
            }
        }

        stage('Deploy Container') {
            steps {
                // Stop and remove existing container if running, then run updated image
                sh "docker stop mario-app || true"
                sh "docker rm mario-app || true"
                sh "docker run -d --name mario-app -p 8600:80 ${DOCKER_HUB_USER}/${IMAGE_NAME}:latest"
            }
        }
    }

    post {
        always {
            sh "docker logout"
        }
    }
}
