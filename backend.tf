terraform {
  backend "s3" {
    bucket         = "my-tf-state-bucket-lab-v1"
    key            = "network/terraform.tfstate"
    region         = "ap-southeast-1"
    dynamodb_table = "terraform-state-lock"
    encrypt        = true
  }
}
