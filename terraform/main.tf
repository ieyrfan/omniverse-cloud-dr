data "aws_ami" "amazon_linux" {
  most_recent = true
  owners      = ["amazon"]
  filter {
    name   = "name"
    values = ["amzn2-ami-hvm-*-x86_64-gp2"]
  }
}

resource "aws_instance" "web" {
  ami                    = data.aws_ami.amazon_linux.id
  instance_type          = var.instance_type
  subnet_id              = aws_subnet.public.id
  vpc_security_group_ids = [aws_security_group.web_sg.id]

  # Simple User Data script to install Apache and serve an index.html
  user_data = <<-EOF
              #!/bin/bash
              yum update -y
              yum install -y httpd
              systemctl start httpd
              systemctl enable httpd
              echo "<h1>Cloud-Based DR Portfolio App - Primary Region</h1><p>This is the main server.</p>" > /var/www/html/index.html
              EOF

  tags = {
    Name   = "${var.environment}-web-server"
    Backup = "true" # Important: This tag tells AWS Backup to back this instance up
  }
}

output "web_server_public_ip" {
  value       = aws_instance.web.public_ip
  description = "The public IP address of the web server"
}
