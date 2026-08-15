# Networking layer: the VPC, subnets, and routing that everything else
# (ECS, ECR, service discovery) runs inside of.

# List of AZs available in this region, used to spread subnets across
# multiple zones for basic high availability.
data "aws_availability_zones" "nameavailable" {
  state = "available"
}

# The virtual network itself.
resource "aws_vpc" "main" {
  cidr_block           = var.vpc_cidr
  enable_dns_hostnames = true
  enable_dns_support   = true

  tags = { Name = "${var.project}-vpc" }
}

# Lets resources in the VPC reach (and be reached from) the public internet.
resource "aws_internet_gateway" "igw" {
  vpc_id = aws_vpc.main.id
  tags   = { Name = "${var.project}-igw" }
}

# Two public subnets, one per AZ, each getting a /24 slice of the VPC CIDR.
# map_public_ip_on_launch means resources here get a public IP automatically.
resource "aws_subnet" "public" {
  count                   = 2
  vpc_id                  = aws_vpc.main.id
  cidr_block              = cidrsubnet(var.vpc_cidr, 8, count.index)
  availability_zone       = data.aws_availability_zones.nameavailable.names[count.index]
  map_public_ip_on_launch = true

  tags = { Name = "${var.project}-public-${count.index}" }
}

# Route table sending all outbound traffic (0.0.0.0/0) through the
# internet gateway — this is what makes the subnets above "public".
resource "aws_route_table" "public" {
  vpc_id = aws_vpc.main.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.igw.id
  }

  tags = { Name = "${var.project}-public-rt" }
}

# Attaches the public route table to both public subnets.
resource "aws_route_table_association" "public" {
  count          = 2
  subnet_id      = aws_subnet.public[count.index].id
  route_table_id = aws_route_table.public.id
}
