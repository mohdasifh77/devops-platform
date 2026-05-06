variable "project_name"        { type = string; default = "myapp" }
variable "environment"         { type = string; default = "dev" }
variable "aws_region"          { type = string; default = "us-east-1" }
variable "owner_email"         { type = string; default = "devops@example.com" }
variable "vpc_cidr"            { type = string; default = "10.0.0.0/16" }
variable "availability_zones"  { type = list(string); default = ["us-east-1a", "us-east-1b"] }
variable "trusted_cidr_blocks" { type = list(string); default = ["0.0.0.0/0"] }
variable "instance_type"       { type = string; default = "t3.micro" }
variable "key_pair_name"       { type = string }
variable "db_name"             { type = string; default = "appdb" }
variable "db_username"         { type = string; default = "appuser" }
variable "db_instance_class"   { type = string; default = "db.t3.micro" }
variable "alarm_email"         { type = string; default = "alerts@example.com" }
