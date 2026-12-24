
terraform {
  backend "s3" {
    #empty: as backends cannot use variables - values comes from
    #backend.hcl at init time

    #basicall, partial backend configuration is applied
  }
}