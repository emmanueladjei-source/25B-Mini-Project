# Custom Frontend AMI (Amazon Linux 2 + Nginx)

## Objective
Create and document a custom AMI with Nginx serving static frontend files.  
AMI will be used by an Auto Scaling Group in Terraform.

---

## Steps

### Launch EC2 instance
- AMI: **Amazon Linux 2**
- Instance type: `t2.micro` or `t3.micro`
- Security group: allow **22 (SSH)** and **80 (HTTP)**
- Key pair: any valid SSH key

### Connect
```bash
ssh -i <key.pem> ec2-user@<EC2_PUBLIC_IP>

# Upload project files
mkdir -p ~/app
scp -i <key.pem> -r web/* ec2-user@<EC2_PUBLIC_IP>:~/app/
scp -i <key.pem> scripts/setup.sh ec2-user@<EC2_PUBLIC_IP>:~/

# Run setup script
chmod +x setup.sh
./setup.sh

# Verify
curl -I http://localhost
sudo systemctl status nginx 

sudo reboot
sudo systemctl status nginx

# Create AMI
 aws ec2 create-image \
  --region <region-name> \
  --instance-id <instance-id> \
  --name "<ami-name>" \
  --description "<description>" \
  [--no-reboot]

INSTANCE_ID=$(curl -s http://169.254.169.254/latest/meta-data/instance-id)
AMI_NAME="frontend-ami-$(date +%Y%m%d)"
aws ec2 create-image --instance-id "$INSTANCE_ID" --name "$AMI_NAME" --description "Frontend Nginx AMI" --no-reboot false

# Get AMI IDS
AMI_ID=$(aws ec2 describe-images --owners self --filters "Name=name,Values=${AMI_NAME}" --query 'Images[0].ImageId' --output text)
echo $AMI_ID

# Store AMI ID in Parameter Store
aws ssm put-parameter \
  --name "custom-amis/reviews-app/frontend-ami-id" \
  --value "$AMI_ID" \
  --type "String" \
  --overwrite
# Verify
aws ssm get-parameter --name "custom-amis/reviews-app/frontend-ami-id" --query 'Parameter.Value' --output text

# Terraform Integration
data "aws_ssm_parameter" "frontend_ami" {
  name = "custom-amis/reviews-app/frontend-ami-id"
}

resource "aws_launch_template" "frontend" {
  image_id      = data.aws_ssm_parameter.frontend_ami.value
  instance_type = "t3.micro"
}
 