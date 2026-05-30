locals {
    apache_user_data = <<-EOF
                #!/bin/bash
                sudo apt update && sudo apt install -y apache2
                sudo systemctl start apache2
                sudo systemctl enable apache2
                echo "<h1>Hello from cloud learner! $(hostname -f)</h1>" | sudo tee /var/www/ntml/index.html
                EOF
}