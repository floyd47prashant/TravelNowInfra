## Fetching the values
Every value in this file comes from one of these three sources

prefix:
var.
source: module "vpc" {} block from env's main.tf 
when its known: before anything runs


prefix:
data.
source: read from AWS (it already exists)
when its known: During plan (terraform plan)
 

prefix:
local.
source: calculated in the file(main.tf) from var. and data.
when its known: During plan


## ask AWS (data.)
The value comes from the provider's region in envs/dev/providers.tf
ex: data.aws_region.current.region = "ap-south-1"

## calculate (local.)
azs = slice(["ap-south-1a", "ap-south-1b", "ap-south-1c"], 0, 2)
The value comes from [data.]

## how does cidrsubnet() function work
cidr_block = cidrsubnet(var.cidr_block, 8, count.index)

we have cidr_block = 10.10.0.0/16

for, subnet 0 (1st octet)
10.10.0.0/16 + 8 bits, 0 = 10.10.0.0/24

for, subnet 1 (2nd octet)
10.10.0.0/16 + 8 bits, 1 = 10.10.1.0/24

Note: here octet means the count loop, from count = var.num_of_az