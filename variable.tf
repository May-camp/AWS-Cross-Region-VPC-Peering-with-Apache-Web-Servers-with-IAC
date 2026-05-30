variable "primary" {
  default = "us-east-1"
}

variable "secondary" {
  default = "us-west-1"
}

variable "primary_cidr_block" {
    default = "10.0.0.0/16"
}

variable "secondary_cidr_block" {
    default = "10.1.0.0/16"
}
