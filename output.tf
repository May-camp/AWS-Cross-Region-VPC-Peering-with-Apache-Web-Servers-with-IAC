output "primary_instance" {
    value = {
       public_ip = aws_instance.primary_ec2.public_ip
       private_ip = aws_instance.primary_ec2.private_ip
    }

}

output "secondary_instance" {
    value = {
       public_ip = aws_instance.secondary_ec2.public_ip
       private_ip = aws_instance.secondary_ec2.private_ip
    }
  
}
