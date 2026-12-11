
# Security Group
resource "aws_security_group" "web_sg" {
  name        = "terraform-nginx-sg"
  description = "Allow SSH and HTTP traffic"

  # SSH from Jenkins EC2
  ingress {
    description     = "SSH from Jenkins EC2"
    from_port       = 22
    to_port         = 22
    protocol        = "tcp"
    security_groups = [var.jenkins_security_group_id]
  }

  # HTTP access
  ingress {
    description = "HTTP"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # Allow outbound traffic
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

# EC2 Instance
resource "aws_instance" "web" {
  ami                    = var.ami_id
  instance_type          = var.instance_type
  key_name               = var.key_name
  vpc_security_group_ids = [aws_security_group.web_sg.id]

  tags = {
    Name = "Terraform-Nginx-Server"
  }
}

# Website Deployment
resource "terraform_data" "website_deployment" {
  triggers_replace = [
    "Website  again  1 updated automatically through Jenkins!"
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
      "echo '<h1>Website  again  1 updated automatically through Jenkins!</h1>' | sudo tee /usr/share/nginx/html/index.html"
    ]
  }
}

# Display public IP
output "website_url" {
  value = "http://${aws_instance.web.public_ip}"
}
