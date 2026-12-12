
pipeline {
    agent any

    environment {
        DOCKER_IMAGE = 'mabialachance/my-demo-app'
    }

    stages {

        stage('Checkout') {
            steps {
                checkout scm
            }
        }

        stage('Build and Push Docker Image') {
            steps {
                script {
                    def imageTag = "${BUILD_NUMBER}"

                    withCredentials([
                        usernamePassword(
                            credentialsId: 'dockerhub-credentials',
                            usernameVariable: 'DOCKERHUB_USER',
                            passwordVariable: 'DOCKERHUB_TOKEN'
                        )
                    ]) {
                        sh '''
                            set +x
                            echo "$DOCKERHUB_TOKEN" | docker login \
                                --username "$DOCKERHUB_USER" \
                                --password-stdin
                        '''

                        try {
                            sh """
                                docker build \
                                    -f Dockerfile \
                                    -t ${DOCKER_IMAGE}:${imageTag} \
                                    -t ${DOCKER_IMAGE}:latest \
                                    .
                            """

                            sh """
                                docker push ${DOCKER_IMAGE}:${imageTag}
                                docker push ${DOCKER_IMAGE}:latest
                            """
                        } finally {
                            sh 'docker logout'
                        }
                    }
                }
            }
        }
    }
}

