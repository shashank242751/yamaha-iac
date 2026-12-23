terraform {
  backend "s3" {
    bucket         = "yamaha-mybenefits-terraform-state"
    key            = "test/terraform.tfstate"
    region         = "ap-northeast-1"
    dynamodb_table = "yamaha-mybenefits-terraform-locks"
    encrypt        = true
  }
}
