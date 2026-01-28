########################################

# 1. Provider Configuration

########################################

provider "aws" {

  region = "ap-south-1"

}



########################################

# 2. S3 Bucket

########################################

resource "aws_s3_bucket" "website" {

  bucket = "terraform-static-site-unique-12345" # MUST be globally unique



  tags = {

    Name = "terraform-static-site"

  }

}



########################################

# 3. Disable S3 Block Public Access

########################################

resource "aws_s3_bucket_public_access_block" "public_access" {

  bucket = aws_s3_bucket.website.id



  block_public_acls       = false

  block_public_policy     = false

  ignore_public_acls      = false

  restrict_public_buckets = false

}



########################################

# 4. Enable Static Website Hosting

########################################

resource "aws_s3_bucket_website_configuration" "website_config" {

  bucket = aws_s3_bucket.website.id



  index_document {

    suffix = "index.html"

  }

}



########################################

# 5. Public Read Bucket Policy (ORDER FIXED)

########################################

resource "aws_s3_bucket_policy" "public_policy" {

  bucket = aws_s3_bucket.website.id



  policy = jsonencode({

    Version = "2012-10-17"

    Statement = [

      {

        Sid       = "PublicReadGetObject"

        Effect    = "Allow"

        Principal = "*"

        Action    = "s3:GetObject"

        Resource  = "${aws_s3_bucket.website.arn}/*"

      }

    ]

  })



  # CRITICAL: Prevents 403 AccessDenied

  depends_on = [

    aws_s3_bucket_public_access_block.public_access

  ]

}



########################################

# 6. Upload index.html

########################################

resource "aws_s3_object" "index" {

  bucket       = aws_s3_bucket.website.id

  key          = "index.html"

  source       = "index.html"

  content_type = "text/html"

}



########################################

# 7. Output Website URL

########################################

output "website_url" {

  value = aws_s3_bucket_website_configuration.website_config.website_endpoint

}


