variable "project_name"       { type = string }
variable "environment"        { type = string }
variable "vpc_id"             { type = string }
variable "public_subnet_ids"  { type = list(string) }
variable "security_group_ids" { type = list(string) }
variable "s3_bucket_name"     { type = string }
variable "acm_certificate_arn" { type = string; default = "" }
variable "common_tags"        { type = map(string); default = {} }
