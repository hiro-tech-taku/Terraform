
resource "aws_s3_bucket" "hirose_s3" {
  bucket                      = "hiro-tech-taku-terraform-tfstate-637423601004"
  bucket_namespace            = "global"
  tags                        = {
    Name = "hirose_s3-${var.env}"
  }
}
