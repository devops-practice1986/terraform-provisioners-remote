resource "aws_instance" "terraform" {
  ami                    = "ami-0220d79f3f480ecf5" # Amazon Linux 2 AMI
  instance_type          = "t2.micro"
  vpc_security_group_ids = [aws_security_group.sg.id]
  tags = {
    Name = "DynamicSG_EC2"

  }
  connection {
    type     = "ssh"
    user     = "ec2-user"
    password = "DevOps321"
    host     = self.public_ip
  }
  # provisioner will execute at the time creation of the resource
  provisioner "remote-exec" {
    inline = [
      "sudo dnf install ansible -y",
      "sudo dnf install nginx -y",
      "sudo systemctl start nginx",
      "sudo systemctl enable nginx",
    ]
  }

   provisioner "remote-exec" {
    when = destroy
    inline = [
      "sudo systemctl stop nginx",
      #"sudo systemctl disable nginx",
    ]
  }
}
resource "aws_security_group" "sg" {
  name        = "SSH_SG_for_provisioner"
  description = "security group for SSH access"

  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }
  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
  tags = {
    Name = "Allow_SSH_SG_for_provisioner"
  }
}
