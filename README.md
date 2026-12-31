# Terraform Task 2: Nginx on EC2 in Two Regions

One `main.tf` creates two Ubuntu 24.04 EC2 instances, in us-east-1 (N. Virginia) and ap-south-1 (Mumbai). Each region gets a security group that opens port 80. `user_data` installs and starts nginx at first boot, and serves a page naming its region.

Tools: AWS EC2, Terraform v1.17.3, AWS CLI v2, run from an Ubuntu 24.04 VM.

Output screenshots: see `Terraform Task 2 Screenshot.docx` in this repo.

## Commands
- terraform init
- terraform validate
- terraform plan -out=tfplan
- terraform apply tfplan
- curl each instance URL to verify nginx
- aws ec2 describe-instances --region us-east-1 (and ap-south-1)
- terraform destroy
