provider "aws" {
    region = "eu-central-2"

}

resource "aws_vpc" "keerthi_example"{
    cidr_block = "10.0.0.0/16"
    instance_tenancy = "default"
    enable_dns_hostnames ="true"
    tags = {
      Name ="keerthi_vpc"
    }

}