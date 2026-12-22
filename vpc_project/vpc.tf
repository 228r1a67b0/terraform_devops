# Configure AWS Provider
provider "aws" {
  region = "eu-central-2"
}

# Create VPC
resource "aws_vpc" "my_vpc1" {
  cidr_block = "10.0.0.0/16"

  tags = {
    Name = "My-VPC"
  }
}

# Create Public Subnet in 2a zone
resource "aws_subnet" "my_pubsub1" {
    vpc_id = aws_vpc.my_vpc1.id
    cidr_block = "10.0.1.0/24"
    availability_zone = "eu-central-2a"
    map_public_ip_on_launch = true

    tags = {
        Name = "Public-Subnet"
    }
  
}

#create private subnet in 2b zone
resource "aws_subnet" "my_prisub" {
    vpc_id = aws_vpc.my_vpc1.id
    cidr_block = "10.0.2.0/24"
    availability_zone = "eu-central-2b"

    tags = {
        Name = "private subnet"
    }

}


#create igw
resource "aws_internet_gateway" "my_igw" {
    vpc_id = aws_vpc.my_vpc1.id

    tags ={
        Name="IGW"
    }
  
}

#create route table for public
resource "aws_route_table" "my_pubrt" {
    vpc_id = aws_vpc.my_vpc1.id

    route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.my_igw.id
    }

    tags = {
        Name = "rt1"
    }
  
}


#associate public rt
resource "aws_route_table_association" "public_rt_ass" {
    subnet_id      = aws_subnet.my_pubsub1.id
    route_table_id = aws_route_table.my_pubrt.id

}


#create elatic ip
resource "aws_eip" "elastic_ip" {
    domain = "vpc"

    tags = {
        Name = "nat_eip"
    }
  
}

#create nat gw
resource "aws_nat_gateway" "natgw" {
    
    allocation_id = aws_eip.elastic_ip.id
    subnet_id     = aws_subnet.my_pubsub1.id

    depends_on = [aws_internet_gateway.my_igw]

    tags ={
        Name = "NATGW"
    }
  
}


#create route table for private
resource "aws_route_table" "private_rt" {
    vpc_id = aws_vpc.my_vpc1.id
    route {
    cidr_block     = "0.0.0.0/0"
    nat_gateway_id = aws_nat_gateway.natgw.id
    }

    tags = {
        Name = "rt2"
    }
  
}

#associate private rt
resource "aws_route_table_association" "private_rt_ass" {
    subnet_id      = aws_subnet.my_prisub.id
    route_table_id = aws_route_table.private_rt.id

}



# Get Amazon Linux 2023 AMI
data "aws_ami" "amazon_linux" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["al2023-ami-2023.*-x86_64"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}



# Security Group for Public EC2
resource "aws_security_group" "my_ec2_sg" {
  name        = "my-ec2-sg"
  description = "Allow SSH access"
  vpc_id      = aws_vpc.my_vpc1.id

  ingress {
    description = "SSH"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/32"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "My-EC2-SG"
  }
}




# Create Amazon Linux EC2 in Public Subnet
resource "aws_instance" "my_ec2" {
  ami                         = data.aws_ami.amazon_linux.id
  instance_type               = "t3.micro"
  subnet_id                   = aws_subnet.my_pubsub1.id
  associate_public_ip_address = true

  vpc_security_group_ids = [
    aws_security_group.my_ec2_sg.id
  ]

  key_name = "dev"

  tags = {
    Name = "My-Public-EC2"
  }

  depends_on = [
    aws_route_table_association.public_rt_ass
  ]
}


output "public_ec2_ip" {
  value = aws_instance.my_ec2.public_ip
}
