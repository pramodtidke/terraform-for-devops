
provider "aws" {

	region = "ap-southeast-2"
}


resource "aws_key_pair" "terra" {
  key_name   = "terra-key"
  public_key = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIC6nCK6uE7w91WDyWSB68ay7c2RfyxzuUh0w1Y9RYMiu ubuntu@ip-172-31-24-130"
}

resource "aws_default_vpc" "default" {
 
}

resource "aws_security_group" "terra-sg" {
  name        = "terra-sg"
  description = "Allow TLS inbound traffic and all outbound traffic"
  vpc_id      = aws_default_vpc.default.id

}

resource "aws_vpc_security_group_ingress_rule" "http" {
  security_group_id = aws_security_group.terra-sg.id
  cidr_ipv4         = "0.0.0.0/0"
  from_port         = 80
  ip_protocol       = "tcp"
  to_port           = 80
}

resource "aws_vpc_security_group_ingress_rule" "ssh" {
  security_group_id = aws_security_group.terra-sg.id
  cidr_ipv4         = "0.0.0.0/0"
  from_port         = 22
  ip_protocol       = "tcp"
  to_port           = 22
}

resource "aws_vpc_security_group_egress_rule" "allow_all" {
  security_group_id = aws_security_group.terra-sg.id
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "-1" # semantically equivalent to all ports
}

resource "aws_instance" "terra-instance" {
  ami           = "ami-0c33c6bd24cee108b"
  instance_type = "t3.micro"
  
  key_name = aws_key_pair.terra.key_name
 
  vpc_security_group_ids = [aws_security_group.terra-sg.id]
  
  root_block_device {
    volume_size = 10        # Size in GiB
    volume_type = "gp3"     # General Purpose SSD
    encrypted   = true 
    }
  tags = {
    Name = "terra-instance"
  }
}




