output "s3_bucket_name" {
  value = module.s3_website.bucket_name
}

output "s3_website_url" {
  value = module.s3_website.website_endpoint
}

output "ec2_public_ip" {
  value = module.compute.instance_public_ip
}

output "ecr_url" {
  value = module.ecr.repository_url
}
