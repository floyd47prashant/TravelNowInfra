
data "aws_region" "current" {}

data "aws_availability_zones" "available" {
  state = "available"
}

locals {
  #slice(list, start, end)
  azs = slice(data.aws_availability_zones.available.names, 0, var.num_of_az)

  #basically means, if nat_mode is none = 0, else if nat_mode is single = 1
  #else one_per_az
  #ternary operator
  #condition ? value if true : value if false
  nat_count = var.nat_mode == "none" ? 0 : (var.nat_mode == "single" ? 1 : var.num_of_az)

  #if each AZ has its own NAT, one route table per AZ
  #else, one shared route table
  private_routetables_count = var.nat_mode == "one_per_az" ? var.num_of_az : 1
}


resource "aws_vpc" "this" {
  cidr_block = var.cidr_block

  #needed for SSM, VPC endpoints and readable hostnames
  #for instances to resolve domain names via AWS's DNS resolver and receive 
  #AWS-generated DNS hostnames for easier routing and service integration
  enable_dns_hostnames = true
  enable_dns_support   = true

  tags = merge(var.tags, { 
    Name = "${var.name}-vpc" 
  })
}

resource "aws_default_security_group" "this" {
  vpc_id = aws_vpc.this.id
  tags = merge(var.tags, { 
    Name = "${var.name}-default-security-locked"
  })
}

resource "aws_internet_gateway" "this" {
  vpc_id = aws_vpc.this.id
  tags = merge(var.tags, { 
    Name = "${var.name}-igw"
  })
}

resource "aws_subnet" "public" {
  #count meta argument tells terraform how many subnets to create :
  #terraform runs the aws_subnet block to (count times, like if count=2, 
  #it loops the block twice), count always starts from 0
  count = var.num_of_az
  vpc_id = aws_vpc.this.id

  #value comes from sliced list from locals block
  availability_zone = local.azs[count.index]
  cidr_block = cidrsubnet(var.cidr_block, 8, count.index)
  map_public_ip_on_launch = false

  tags = merge(var.tags, {
    Name = "${var.name}-public-${local.azs[count.index]}"
    Tier = "public"
  })
}

resource "aws_subnet" "private" {
  count = var.num_of_az

  vpc_id            = aws_vpc.this.id
  availability_zone = local.azs[count.index]
  cidr_block        = cidrsubnet(var.cidr_block, 8, count.index + 10) # x.x.10.0/24, x.x.11.0/24, ...

  tags = merge(var.tags, {
    Name = "${var.name}-private-${local.azs[count.index]}"
    Tier = "private"
  })
}

#
## PUBLIC ROUTING
#
resource "aws_route_table" "public" {
  vpc_id = aws_vpc.this.id
  tags = merge(var.tags, { 
    Name = "${var.name}-public-routing"
  })
}

resource "aws_route" "public_internet" {
  route_table_id = aws_route_table.public.id
  destination_cidr_block = "0.0.0.0/0"
  gateway_id = aws_internet_gateway.this.id
}

resource "aws_route_table_association" "public" {
    count = var.num_of_az

    subnet_id = aws_subnet.public[count.index].id
    route_table_id = aws_route_table.public.id
}

#
## PRIVATE ROUTING
#

resource "aws_route_table" "private" {
  count = local.private_routetables_count

  vpc_id = aws_vpc.this.id
  tags = merge(var.tags, {
    Name = "${var.name}-private-routetable-${count.index}"
  })
}

resource "aws_route_table_association" "private" {
  count = var.num_of_az

  subnet_id = aws_subnet.private[count.index].id
  route_table_id = aws_route_table.private[var.nat_mode == "one_per_az" ? count.index : 0].id
}

#
## s3 gateway endpoint, such that S3 traffic stays inside AWS
#

resource "aws_vpc_endpoint" "s3" {
  vpc_id = aws_vpc.this.id
  vpc_endpoint_type = "Gateway"
  service_name = "com.amazon.aws.${data.aws_region.current.region}.s3"
  route_table_ids = concat([aws_route_table.public.id], aws_route_table.private[*].id)

  tags = merge(var.tags, {
    Name = "${var.name}-s3-endpoint"
  })
}