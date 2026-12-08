
pipeline {

    agent any

    options {
        timestamps()
        disableConcurrentBuilds()
    }

    environment {

        // Replace with your Docker Hub username and repository
        DOCKERHUB_REPO = 'ninadm7/devops-static-web'

        // Replace with the KIND EC2 private IP
        KIND_HOST = '172.31.1.17'

        // Ubuntu user on the KIND EC2 instance
        KIND_USER = 'ubuntu'
    }

    stages {

        // STAGE 1: CHECKOUT
        stage('Git Checkout') {

            steps {

                echo 'Checking out application source code'

                checkout scm

                sh 'ls -la'
            }
        }

        // STAGE 2: BUILD DOCKER IMAGE
        stage('Docker Build') {

            steps {

                script {

                    env.IMAGE = "${DOCKERHUB_REPO}:${BUILD_NUMBER}"
                }

                echo "Building Docker image: ${IMAGE}"

                sh '''
                    docker build -t "$IMAGE" .
                '''

            }
        }

        // STAGE 3: PUSH IMAGE TO DOCKER HUB
        stage('Push to Docker Hub') {

            steps {

                withCredentials([
                    usernamePassword(
                        credentialsId: 'dockerhub-creds',
                        usernameVariable: 'DH_USER',
                        passwordVariable: 'DH_TOKEN'
                    )
                ]) {

                    sh '''
                        echo "$DH_TOKEN" | docker login \
                            -u "$DH_USER" --password-stdin

                        docker push "$IMAGE"

                        docker logout
                    '''
                }
            }
        }

        // STAGE 4: DEPLOY TO KIND CLUSTER
        stage('Deploy to Kubernetes') {

            steps {

                script {

                    // Insert the actual image name into the YAML
                    sh '''
                        sed "s|IMAGE_PLACEHOLDER|$IMAGE|g" \
                        k8s/deployment.yaml > deployment-rendered.yaml
                    '''
                }

                // SSH Agent credential connects Jenkins to KIND EC2
                sshagent(credentials: ['kind-ssh-key']) {

                    sh '''
                        mkdir -p ~/.ssh

                        ssh-keyscan -H "$KIND_HOST" \
                            >> ~/.ssh/known_hosts 2>/dev/null

                        scp deployment-rendered.yaml \
                            k8s/service.yaml \
                            "$KIND_USER@$KIND_HOST:/tmp/"

                        ssh "$KIND_USER@$KIND_HOST" "

                            kubectl apply \
                                -f /tmp/service.yaml \
                                -f /tmp/deployment-rendered.yaml

                            kubectl rollout status \
                                deployment/devops-web \
                                --timeout=180s

                            kubectl get deployment devops-web

                            kubectl get pods -o wide

                            kubectl get svc devops-web-service
                        "
                    '''
                }
            }
        }

        // STAGE 5: FINAL VERIFICATION
        stage('Deployment Verification') {

            steps {

                echo 'Kubernetes deployment completed successfully'

                echo "Docker image deployed: ${IMAGE}"

                echo 'Expected application replicas: 3'
            }
        }
    }

    post {

        success {

            echo 'CI/CD PIPELINE COMPLETED SUCCESSFULLY!'
        }

        failure {

            echo 'CI/CD PIPELINE FAILED. Check the console output.'
        }
    }
}
