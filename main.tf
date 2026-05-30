resource "aws_vpc" "primary_vpc" {
    provider = aws.primary
    cidr_block = var.primary_cidr_block
    enable_dns_hostnames = true

    tags = {
        Name = "primary_vpc-${var.primary}"
    }

}

resource "aws_vpc" "secondary_vpc" {
    provider = aws.secondary
    cidr_block = var.secondary_cidr_block
    enable_dns_hostnames = true

    tags = {
        Name = "secondary_vpc-${var.secondary}"
    }

}

resource "aws_subnet" "primary_subnet" {
  provider = aws.primary
  vpc_id     = aws_vpc.primary_vpc.id
  cidr_block = var.primary_cidr_block
  availability_zone = "${var.primary}a"
  map_public_ip_on_launch = true

  tags = {
    Name = "primary_subnet"
  }
}

resource "aws_subnet" "secondary_subnet" {
  provider = aws.secondary
  vpc_id     = aws_vpc.secondary_vpc.id
  cidr_block = var.secondary_cidr_block
  availability_zone = "${var.secondary}a"
  map_public_ip_on_launch = true

  tags = {
    Name = "secondary_subnet"
  }
}

resource "aws_internet_gateway" "primary_gw" {
  provider = aws.primary
  vpc_id = aws_vpc.primary_vpc.id

  tags = {
    Name = "primary_gw"
  }
}

resource "aws_internet_gateway" "secondary_gw" {
  provider = aws.secondary
  vpc_id = aws_vpc.secondary_vpc.id

  tags = {
    Name = "secondary_gw"
  }
}

resource "aws_route_table" "primary_rt" {
  provider = aws.primary
  vpc_id = aws_vpc.primary_vpc.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.primary_gw.id
  }

  tags = {
    Name = "primary_rt"
  }
}

resource "aws_route_table" "secondary_rt" {
  provider = aws.secondary
  vpc_id = aws_vpc.secondary_vpc.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.secondary_gw.id
  }

  tags = {
    Name = "secondary_rt"
  }
}

resource "aws_route_table_association" "primary_association" {
  provider = aws.primary
  subnet_id      = aws_subnet.primary_subnet.id
  route_table_id = aws_route_table.primary_rt.id
}

resource "aws_route_table_association" "secondary_association" {
  provider = aws.secondary
  subnet_id      = aws_subnet.secondary_subnet.id
  route_table_id = aws_route_table.secondary_rt.id
}

resource "aws_vpc_peering_connection" "primary_to_secondary" {
  provider = aws.primary
  vpc_id        = aws_vpc.primary_vpc.id
  peer_vpc_id   = aws_vpc.secondary_vpc.id
  peer_region = var.secondary 
  auto_accept = false

  tags = {
    Name = "primary_to_secondary"
    Environment = "Demo"
      }
}


resource "aws_vpc_peering_connection_accepter" "secondary_accepter" {
  provider                  = aws.secondary
  vpc_peering_connection_id = aws_vpc_peering_connection.primary_to_secondary.id
  auto_accept               = true

  tags = {
     Name = "secondary_accepter"
  }
}

resource "aws_route" "primary_to_secondary-route" {
  provider = aws.primary
  route_table_id            = aws_route_table.primary_rt.id
  destination_cidr_block    = var.secondary_cidr_block
  vpc_peering_connection_id = aws_vpc_peering_connection.primary_to_secondary.id
  depends_on                = [aws_vpc_peering_connection_accepter.secondary_accepter]
}

resource "aws_route" "secondary_to_primary-route" {
   provider = aws.secondary
  route_table_id            = aws_route_table.secondary_rt.id
  destination_cidr_block    = var.primary_cidr_block
  vpc_peering_connection_id = aws_vpc_peering_connection.primary_to_secondary.id
  depends_on                = [aws_vpc_peering_connection_accepter.secondary_accepter]
}

resource "aws_security_group" "primary_sg" {
  provider = aws.primary
  name        = "primary_ec2_sg"
  description = "Allow HTTP public traffic and ICMP private traffic "
  vpc_id      = aws_vpc.primary_vpc.id

  ingress {
    description      = "TLS from VPC"
    from_port        = 443
    to_port          = 443
    protocol         = "tcp"
    cidr_blocks      = ["0.0.0.0/0"]
  }
  
  ingress {
    description      = "ICMP from VPC"
    from_port        = -1
    to_port          = -1
    protocol         = "icmp"
    cidr_blocks      = [aws_vpc.secondary_vpc.cidr_block]
  }

  egress {
    from_port        = 0
    to_port          = 0
    protocol         = "-1"
    cidr_blocks      = ["0.0.0.0/0"]
  }

  tags = {
    Name = "primary_ec2_sg"
  }
}

resource "aws_security_group" "secondary_sg" {
  provider = aws.secondary
  name        = "secondary_ec2_sg"
  description = "Allow HTTP public traffic and ICMP private traffic "
  vpc_id      = aws_vpc.secondary_vpc.id

  ingress {
    description      = "TLS from VPC"
    from_port        = 443
    to_port          = 443
    protocol         = "tcp"
    cidr_blocks      = ["0.0.0.0/0"]
  }
  
  ingress {
    description      = "ICMP from VPC"
    from_port        = -1
    to_port          = -1
    protocol         = "icmp"
    cidr_blocks      = [aws_vpc.primary_vpc.cidr_block]
  }

  egress {
    from_port        = 0
    to_port          = 0
    protocol         = "-1"
    cidr_blocks      = ["0.0.0.0/0"]
  }

  tags = {
    Name = "secondary_ec2_sg"
  }
}

resource "aws_instance" "primary_ec2" {
  provider = aws.primary
  ami           = "ami-df5de72bdb3b"
  instance_type = "t2.micro"
  subnet_id     = aws_subnet.primary_subnet.id
  vpc_security_group_ids = [aws_security_group.primary_sg.id]

  user_data = local.apache_user_data

  tags = {
    Name = "primary_ec2"
  }
}

resource "aws_instance" "secondary_ec2" {
  provider = aws.secondary
  ami           = "ami-df5de72bdb3b"
  instance_type = "t2.micro"
  subnet_id     = aws_subnet.secondary_subnet.id
  vpc_security_group_ids = [aws_security_group.secondary_sg.id] 
  user_data = local.apache_user_data

  tags = {
    Name = "secondary_ec2"
  }
}

