project_name       = "sample-app"
environment        = "dev"
aws_region         = "us-west-2"
vpc_cidr           = "10.80.0.0/16"
enable_nat_gateway = false

subnet_cidrs = {
  public  = ["10.80.1.0/24", "10.80.2.0/24"]
  private = ["10.80.11.0/24", "10.80.12.0/24"]
}
