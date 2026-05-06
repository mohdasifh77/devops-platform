variable "project_name"       { type = string }
variable "environment"        { type = string }
variable "aws_region"         { type = string }
variable "instance_type"      { type = string; default = "t3.micro" }
variable "key_pair_name"      { type = string }
variable "private_subnet_ids" { type = list(string) }
variable "security_group_ids" { type = list(string) }
variable "target_group_arns"  { type = list(string) }
variable "s3_bucket_name"     { type = string }
variable "db_secret_name"     { type = string }
variable "asg_min_size"       { type = number; default = 1 }
variable "asg_max_size"       { type = number; default = 4 }
variable "asg_desired_capacity" { type = number; default = 2 }
variable "common_tags"        { type = map(string); default = {} }
