#!/bin/bash

################################################################################
# EC2 Provisioning Script - AWS CLI
# Creates and configures EC2 instance for podcast generator
################################################################################

set -e

echo "=================================="
echo "☁️  EC2 PROVISIONING - AWS CLI"
echo "=================================="

# Colors
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

# Configuration
INSTANCE_TYPE="t2.micro"
AMI_ID="ami-0c55b159cbfafe1f0"  # Amazon Linux 2 (update for your region)
KEY_NAME="podcast-key"
SECURITY_GROUP_NAME="podcast-sg"
INSTANCE_NAME="podcast-generator"

# Check AWS CLI
command -v aws >/dev/null 2>&1 || {
    echo -e "${RED}❌ AWS CLI not found. Please install it.${NC}"
    exit 1
}

# Check AWS credentials
echo -e "\n${YELLOW}Checking AWS credentials...${NC}"
aws sts get-caller-identity >/dev/null 2>&1 || {
    echo -e "${RED}❌ AWS credentials not configured. Run 'aws configure'${NC}"
    exit 1
}

echo -e "${GREEN}✅ AWS credentials verified${NC}"

# Create security group
echo -e "\n${YELLOW}Creating security group...${NC}"

SG_ID=$(aws ec2 create-security-group \
    --group-name $SECURITY_GROUP_NAME \
    --description "Security group for podcast generator" \
    --output text --query 'GroupId' 2>/dev/null || \
    aws ec2 describe-security-groups \
    --group-names $SECURITY_GROUP_NAME \
    --output text --query 'SecurityGroups[0].GroupId')

echo -e "${GREEN}✅ Security Group: $SG_ID${NC}"

# Add security group rules
echo -e "\n${YELLOW}Configuring security group rules...${NC}"

aws ec2 authorize-security-group-ingress \
    --group-id $SG_ID \
    --protocol tcp \
    --port 22 \
    --cidr 0.0.0.0/0 2>/dev/null || echo "  SSH rule already exists"

aws ec2 authorize-security-group-ingress \
    --group-id $SG_ID \
    --protocol tcp \
    --port 5000 \
    --cidr 0.0.0.0/0 2>/dev/null || echo "  Port 5000 rule already exists"

aws ec2 authorize-security-group-ingress \
    --group-id $SG_ID \
    --protocol tcp \
    --port 80 \
    --cidr 0.0.0.0/0 2>/dev/null || echo "  HTTP rule already exists"

echo -e "${GREEN}✅ Security group configured${NC}"

# Create user data script
cat > /tmp/user-data.sh <<'EOF'
#!/bin/bash
yum update -y
yum install -y docker git

# Start Docker
systemctl start docker
systemctl enable docker

# Add ec2-user to docker group
usermod -aG docker ec2-user

# Install Docker Compose
curl -L "https://github.com/docker/compose/releases/latest/download/docker-compose-$(uname -s)-$(uname -m)" -o /usr/local/bin/docker-compose
chmod +x /usr/local/bin/docker-compose

# Create directory for app
mkdir -p /home/ec2-user/podcast-app

echo "Docker and Docker Compose installed successfully" > /home/ec2-user/install.log
EOF

# Launch EC2 instance
echo -e "\n${YELLOW}Launching EC2 instance...${NC}"

INSTANCE_ID=$(aws ec2 run-instances \
    --image-id $AMI_ID \
    --instance-type $INSTANCE_TYPE \
    --key-name $KEY_NAME \
    --security-group-ids $SG_ID \
    --user-data file:///tmp/user-data.sh \
    --tag-specifications "ResourceType=instance,Tags=[{Key=Name,Value=$INSTANCE_NAME}]" \
    --output text --query 'Instances[0].InstanceId')

echo -e "${GREEN}✅ Instance launched: $INSTANCE_ID${NC}"

# Wait for instance to be running
echo -e "\n${YELLOW}Waiting for instance to be running...${NC}"
aws ec2 wait instance-running --instance-ids $INSTANCE_ID

echo -e "${GREEN}✅ Instance is running${NC}"

# Get public IP
PUBLIC_IP=$(aws ec2 describe-instances \
    --instance-ids $INSTANCE_ID \
    --query 'Reservations[0].Instances[0].PublicIpAddress' \
    --output text)

echo -e "\n${GREEN}=================================="
echo "✅ EC2 INSTANCE PROVISIONED!"
echo "==================================${NC}"
echo ""
echo "📋 Instance Details:"
echo "   Instance ID: $INSTANCE_ID"
echo "   Public IP:   $PUBLIC_IP"
echo "   Type:        $INSTANCE_TYPE"
echo ""
echo "⏳ Wait 2-3 minutes for initialization to complete"
echo ""
echo "🔐 SSH Access:"
echo "   ssh -i $KEY_NAME.pem ec2-user@$PUBLIC_IP"
echo ""
echo "📝 Next Steps:"
echo "   1. SSH into the instance"
echo "   2. Clone your repository"
echo "   3. Run: cd devops-innovative && ./scripts/deploy-ec2.sh"
echo ""

rm /tmp/user-data.sh
