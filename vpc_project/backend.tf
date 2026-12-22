terraform {
  backend "s3" {
    bucket       = "bucket-remotebackend"
    key          = "vpc/terraform.tfstate"
    region       = "eu-central-2"
    encrypt      = true
    use_lockfile = true
  }
}
