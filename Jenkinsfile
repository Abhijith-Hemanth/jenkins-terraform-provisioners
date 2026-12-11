pipeline {
    agent any

    environment {
        TF_VAR_aws_region                = 'YOUR_AWS_REGION'
        TF_VAR_ami_id                    = 'YOUR_AMI_ID'
        TF_VAR_instance_type             = 'YOUR_INSTANCE_TYPE'
        TF_VAR_key_name                  = 'YOUR_KEY_PAIR_NAME'
        TF_VAR_jenkins_security_group_id = 'YOUR_JENKINS_SECURITY_GROUP_ID'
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
            terraform fmt -recursive
            terraform validate
        '''
    }
}

       
stage('Terraform Plan and Apply') {
    steps {
        withCredentials([
            file(credentialsId: 'frontend-ssh-key', variable: 'SSH_KEY')
        ]) {
            sh '''
                set +x
                export TF_VAR_private_key_path="$SSH_KEY"
                terraform plan -input=false -out=tfplan
            '''

            input message: 'Review the Terraform plan. Do you want to apply these changes?',
                  ok: 'Yes, Apply'

            sh '''
                set +x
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