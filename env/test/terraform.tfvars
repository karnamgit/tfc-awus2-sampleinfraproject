project_name       = "sample-app"
environment        = "test"
aws_region         = "us-west-2"
vpc_cidr           = "10.81.0.0/16"
enable_nat_gateway = false

subnet_cidrs = {
  public  = ["10.81.1.0/24", "10.81.2.0/24"]
  private = ["10.81.11.0/24", "10.81.12.0/24"]
}
