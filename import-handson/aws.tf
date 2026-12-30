module "aws_vpc" {
  source = "./modules/aws/vpc"
  env = "dev"
}

module "aws_subnet" {
    source = "./modules/aws/subnet"
    env = "dev"
    vpc_id = module.aws_vpc.id_hirose_vpc
}
