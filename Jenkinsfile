pipeline {
    agent any

    environment {
        TF_VAR_aws_region                = 'us-east-1'
        TF_VAR_ami_id                    = 'ami-00be561c77abfcb70'
        TF_VAR_instance_type             = 't2.micro'
        TF_VAR_key_name                  = 'mykeyee'
        TF_VAR_jenkins_security_group_id = 'sg-0dc9e8a64a3490fbf'
    }

    stages {

        stage('Checkout') {
            steps {
                echo 'Downloading Terraform files from GitHub...'
                checkout scm
            }
        }

        stage('Terraform Init') {
            steps {
                withCredentials([
                    file(credentialsId: 'frontend-ssh-key', variable: 'SSH_KEY')
                ]) {
                    sh '''
                        set +x
                        export TF_VAR_private_key_path="$SSH_KEY"
                        terraform init
                    '''
                }
            }
        }

        stage('Terraform Validate') {
            steps {
                sh '''
                    terraform fmt -check
                    terraform validate
                '''
            }
        }

        stage('Terraform Plan') {
            steps {
                withCredentials([
                    file(credentialsId: 'frontend-ssh-key', variable: 'SSH_KEY')
                ]) {
                    sh '''
                        set +x
                        export TF_VAR_private_key_path="$SSH_KEY"
                        terraform plan -input=false -out=tfplan
                    '''
                }
            }
        }

        stage('Approval') {
            steps {
                input message: 'Review the Terraform plan. Do you want to apply these changes?',
                      ok: 'Yes, Apply'
            }
        }

        stage('Terraform Apply') {
            steps {
                sh '''
                    set +x
                    terraform apply -input=false -auto-approve tfplan
                '''
            }
        }

        stage('Show Website URL') {
            steps {
                sh 'terraform output'
            }
        }
    }

    post {
        success {
            echo 'Terraform pipeline completed successfully!'
        }

        failure {
            echo 'Terraform pipeline failed. Check the Jenkins console output.'
        }
    }
}