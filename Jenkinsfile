pipeline {
    agent any

    environment {
        // Use the same values from your local terraform.tfvars
        TF_VAR_aws_region                = 'us-east-1'
        TF_VAR_ami_id                    = 'ami-0f9601fd6d013c5fe'
        TF_VAR_instance_type             = 't2.micro'
        TF_VAR_key_name                  = 'mykeyee'
        TF_VAR_jenkins_security_group_id = 'sg-0878c8758031a200e'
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
                       terraform init -input=false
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
                withCredentials([
                    file(credentialsId: 'frontend-ssh-key', variable: 'SSH_KEY')
                ]) {
                    sh '''
                        set +x
                        export TF_VAR_private_key_path="$SSH_KEY"
                        terraform apply -input=false -auto-approve tfplan
                    '''
                }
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
