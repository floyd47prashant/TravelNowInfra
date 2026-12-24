resource "aws_s3_bucket" "state" {
  bucket = var.state_bucket_name

  tags = {
    Name = "${var.project}-tf-state"
  }

  lifecycle {
    prevent_destroy = true
  }
}


resource "aws_s3_bucket_public_access_block" "state" {
  bucket = aws_s3_bucket.state.id

  # set all 4 booleans to true
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}


resource "aws_s3_bucket_server_side_encryption_configuration" "state" {
  bucket = aws_s3_bucket.state.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm     = "aws:kms"
      
      #if we leave out this, AWS uses its own shared key
      #that is aws/s3m, instead of ours
      kms_master_key_id = aws_kms_key.state.arn
    }
    bucket_key_enabled = true
  }
}


resource "aws_s3_bucket_versioning" "state" {
  bucket = aws_s3_bucket.state.id

  versioning_configuration {
    status = "Enabled"
  }
}


resource "aws_s3_bucket_ownership_controls" "state" {
  bucket = aws_s3_bucket.state.id

  rule {
    #anything dropped into this bucket belongs to me, no
    #matter which AWS account uploaded it
    object_ownership = "BucketOwnerEnforced"
  }
}


resource "aws_kms_key" "state" {
  description             = "terraform state encryption"
  
  #auto renewal of secret material inside the key every year
  enable_key_rotation     = true
  deletion_window_in_days = 45

  lifecycle {
    prevent_destroy = true
  }
}

resource "aws_kms_alias" "state" {
  name          = "alias/terraform-state-bucket"
  target_key_id = aws_kms_key.state.key_id
}