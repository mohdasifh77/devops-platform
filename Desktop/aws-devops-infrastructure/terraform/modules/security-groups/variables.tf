variable "project_name"        { type = string }
variable "environment"         { type = string }
variable "vpc_id"              { type = string }
variable "trusted_cidr_blocks" { type = list(string); default = ["10.0.0.0/8"] }
variable "common_tags"         { type = map(string); default = {} }
