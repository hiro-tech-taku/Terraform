module "aws_vpc" {
  source = "./modules/aws/vpc"
  env = "dev"
}

module "aws_subnet" {
    source = "./modules/aws/subnet"
    env = "dev"
    vpc_id = module.aws_vpc.id_hirose_vpc
}

module "aws_s3" {
    source = "./modules/aws/s3"
    env = "dev"
  
}