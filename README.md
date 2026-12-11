# Jenkins + Terraform Provisioners Automation

## Project Overview

This project demonstrates Infrastructure as Code (IaC) and CI/CD automation using **Terraform, Jenkins, AWS EC2, GitHub, and Nginx**.

Terraform provisions an EC2 instance on AWS and installs Nginx using the `remote-exec` provisioner.

Jenkins automates the Terraform workflow whenever changes are pushed to the GitHub repository. A GitHub webhook triggers the Jenkins pipeline automatically.

The project also uses Terraform's `terraform_data` resource to update website content on an existing EC2 instance without recreating the instance.

## Architecture

```text
Developer
    |
    | Git Push
    v
GitHub Repository
    |
    | Webhook Trigger
    v
Jenkins Server (Ubuntu EC2)
    |
    | Terraform Init
    | Terraform Validate
    | Terraform Plan
    | Manual Approval
    | Terraform Apply
    |
    v
AWS EC2 Instance (Amazon Linux 2023)
    |
    | SSH Connection
    | Install Nginx
    | Deploy Website
    v
Website Accessible through Public IP
```

## Technologies Used

- **AWS EC2** – Hosts the Jenkins server and website server.
- **Terraform** – Provisions AWS infrastructure and manages deployment.
- **Jenkins** – Automates the CI/CD pipeline.
- **Git and GitHub** – Version control and source code management.
- **GitHub Webhook** – Automatically triggers Jenkins after a push.
- **Nginx** – Web server used to host the website.
- **Amazon S3** – Stores Terraform remote state.
- **SSH** – Allows Jenkins to connect to the website EC2 instance.

## AWS Infrastructure

The project uses two EC2 instances:

### 1. Jenkins Server

- Operating System: Ubuntu
- Instance Type: t3.medium
- Installed tools:
  - Java
  - Jenkins
  - Git
  - Terraform
  - AWS CLI

### 2. Website Server

- Operating System: Amazon Linux 2023
- Instance Type: t2.micro
- Web Server: Nginx
- SSH User: ec2-user

The Jenkins server connects to the website server through its private IP address using SSH.

## Project Directory Structure

```text
jenkins-terraform-provisioners/
│
├── main.tf
├── provider.tf
├── variables.tf
├── terraform.tfvars
├── .gitignore
├── .terraform.lock.hcl
├── Jenkinsfile
└── README.md
```

## Terraform Configuration

Terraform is used to:

1. Create a security group allowing SSH access from Jenkins and HTTP access from the internet.
2. Create an Amazon EC2 instance.
3. Connect to the instance using SSH.
4. Install and configure Nginx.
5. Deploy website content.
6. Display the website's public IP address.

### Terraform Provisioners

The project uses the `remote-exec` provisioner to execute commands on the remote EC2 instance.

The `terraform_data` resource manages website deployment separately from EC2 creation.

This allows website content to be updated without replacing the existing EC2 instance.

Example:

```hcl
resource "terraform_data" "website_deployment" {
  triggers_replace = [
    "Website updated automatically through Jenkins!"
  ]

  connection {
    type        = "ssh"
    user        = "ec2-user"
    private_key = file(var.private_key_path)
    host        = aws_instance.web.private_ip
  }

  provisioner "remote-exec" {
    inline = [
      "sudo dnf install nginx -y",
      "sudo systemctl enable nginx",
      "sudo systemctl start nginx",
      "echo '<h1>Website updated automatically through Jenkins!</h1>' | sudo tee /usr/share/nginx/html/index.html"
    ]
  }
}
```

**Note:** When changing the website content, update both the `triggers_replace` value and the corresponding HTML command. Terraform then detects the change and reruns the deployment.

## Terraform Remote Backend

The Terraform state file is stored remotely in an AWS S3 bucket.

Example backend configuration:

```hcl
terraform {
  backend "s3" {
    bucket       = "jenkins-terraform-state-2026-abhijith"
    key          = "jenkins-terraform/terraform.tfstate"
    region       = "us-east-1"
    use_lockfile = true
  }
}
```

This allows Jenkins to access the shared Terraform state stored in S3.

The Jenkins EC2 instance uses an attached IAM role to access the required AWS resources.

## Jenkins Pipeline

The Jenkins pipeline automates the following stages:

1. **Checkout** – Downloads the Terraform configuration from GitHub.
2. **Terraform Init** – Initializes Terraform and configures the S3 backend.
3. **Terraform Validate** – Formats and validates the Terraform configuration.
4. **Terraform Plan** – Generates an execution plan.
5. **Manual Approval** – Waits for administrator approval.
6. **Terraform Apply** – Applies the approved Terraform changes.
7. **Show Website URL** – Displays the website URL.

## Jenkins Credentials

The SSH private key is stored securely in Jenkins Credentials as a Secret file.

Credential ID:

```text
frontend-ssh-key
```

The Jenkins pipeline uses this credential to establish an SSH connection to the website EC2 instance.

The private key is not stored in the GitHub repository.

## GitHub Webhook Integration

A GitHub webhook is configured to trigger Jenkins whenever changes are pushed to the main branch.

Webhook URL:

```text
http://JENKINS_PUBLIC_IP:8080/github-webhook/
```

Jenkins job configuration:

- Source Code Management: Git
- Repository URL: GitHub repository URL
- Branch: `*/main`
- Script Path: `Jenkinsfile`
- Build Trigger: GitHub hook trigger for GITScm polling

## How to Run the Project

### Step 1: Clone the repository

```bash
git clone https://github.com/Abhijith-Hemanth/jenkins-terraform-provisioners.git
cd jenkins-terraform-provisioners
```

### Step 2: Configure Terraform variables

Update `terraform.tfvars` and configure the required values, such as:

- AWS region
- AMI ID
- EC2 instance type
- AWS key pair name
- Jenkins security group ID
- SSH private key path

Do not commit private keys or sensitive credentials to GitHub.

### Step 3: Initialize Terraform

```bash
terraform init
```

### Step 4: Validate Terraform configuration

```bash
terraform fmt
terraform validate
```

### Step 5: Create an execution plan

```bash
terraform plan
```

### Step 6: Apply the configuration

```bash
terraform apply
```

In the automated workflow, Jenkins performs these Terraform operations after receiving a GitHub webhook.

## Updating Website Content

To update the website:

1. Open `main.tf`.
2. Modify the HTML content inside the `terraform_data.website_deployment` resource.
3. Update the `triggers_replace` value to match the new content.
4. Commit and push the changes to GitHub.

Example:

```bash
git add main.tf
git commit -m "Update website content"
git push origin main
```

The GitHub webhook triggers Jenkins.

Jenkins runs Terraform Plan and waits for approval. After approval, Terraform replaces the deployment resource and executes the remote commands again.

The existing website EC2 instance is not replaced.

## Important Terraform Commands

| Command | Purpose |
|---|---|
| `terraform init` | Initialize Terraform |
| `terraform fmt` | Format Terraform files |
| `terraform validate` | Validate configuration |
| `terraform plan` | Preview infrastructure changes |
| `terraform apply` | Apply infrastructure changes |
| `terraform output` | Display Terraform outputs |
| `terraform state list` | List resources in Terraform state |
| `terraform destroy` | Destroy managed infrastructure |

## Security Considerations

- Store SSH private keys in Jenkins Credentials.
- Never upload `.pem` files to GitHub.
- Use an IAM role for Jenkins AWS access instead of hardcoding access keys.
- Restrict SSH access to the Jenkins security group.
- Allow HTTP traffic through port 80.
- Protect the Terraform state file stored in S3.
- Avoid committing sensitive values in `terraform.tfvars`.

## Learning Outcomes

Through this project, I learned:

- Terraform infrastructure provisioning on AWS.
- Terraform remote state management using S3.
- Using Terraform provisioners for remote configuration.
- Using `terraform_data` for repeatable deployments.
- Jenkins CI/CD pipeline creation.
- GitHub webhook integration with Jenkins.
- Secure SSH communication between EC2 instances.
- Automating website deployment using Jenkins and Terraform.

## Author

**Abhijith Hemanth**

GitHub Repository:  
https://github.com/Abhijith-Hemanth/jenkins-terraform-provisioners
