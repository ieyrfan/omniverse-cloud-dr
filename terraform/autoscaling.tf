resource "aws_launch_template" "web_lt" {
  name_prefix   = "${var.environment}-web-"
  image_id      = data.aws_ami.amazon_linux.id
  instance_type = var.instance_type

  network_interfaces {
    associate_public_ip_address = true
    security_groups             = [aws_security_group.web_sg.id]
  }

  user_data = base64encode(<<-EOF
              #!/bin/bash
              yum update -y
              # Install Node.js for our React Dashboard
              curl -fsSL https://rpm.nodesource.com/setup_18.x | bash -
              yum install -y nodejs git
              
              # Here we would normally clone the repo and start the React app
              echo "Starting Enterprise Dashboard Server..." > /var/log/user-data.log
              EOF
  )

  tag_specifications {
    resource_type = "instance"
    tags = {
      Name   = "${var.environment}-asg-web"
      Backup = "true"
    }
  }
}

resource "aws_autoscaling_group" "web_asg" {
  name                = "${var.environment}-web-asg"
  vpc_zone_identifier = [aws_subnet.public.id, aws_subnet.public_2.id]
  desired_capacity    = 2
  max_size            = 4
  min_size            = 1

  target_group_arns = [aws_lb_target_group.web_tg.arn]

  launch_template {
    id      = aws_launch_template.web_lt.id
    version = "$Latest"
  }
}
