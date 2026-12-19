
resource "aws_ecr_repository" "travel_now" {
  name = "${var.project}-${var.environment}-app"
  
  #allow re-pushing "latest"
  image_tag_mutability = "MUTABLE"
  force_delete = true  

  #aws image check for known security vulnerabilities
  #every time we push the image
  image_scanning_configuration {
    scan_on_push = true
  }
}