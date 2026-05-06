variable "project_name"        { type = string }
variable "environment"         { type = string }
variable "private_subnet_ids"  { type = list(string) }
variable "security_group_ids"  { type = list(string) }
variable "db_name"             { type = string; default = "appdb" }
variable "db_username"         { type = string; default = "appuser" }
variable "db_instance_class"   { type = string; default = "db.t3.micro" }
variable "allocated_storage"   { type = number; default = 20 }
variable "max_allocated_storage" { type = number; default = 100 }
variable "common_tags"         { type = map(string); default = {} }
