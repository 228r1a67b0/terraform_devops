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




