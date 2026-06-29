terraform {
  backend "s3" {
    bucket   = ""
    key      = "backend/fun"
    region   = "us-east-1"
    
  }
}
