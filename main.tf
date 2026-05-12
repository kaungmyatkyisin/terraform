# ၁။ Provider သတ်မှတ်ခြင်း (Terraform တွင် မဖြစ်မနေ လိုအပ်ပါသည်)
provider "aws" {
  region = "ap-southeast-1"
}

# ==========================================
# ၁။ Workload VPC
# ==========================================
resource "aws_vpc" "workload" {
  cidr_block           = "10.0.0.0/16"
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = {
    Name = "Workload-VPC"
  }
}

# App Private Subnet A
resource "aws_subnet" "app_private_a" {
  vpc_id            = aws_vpc.workload.id
  cidr_block        = "10.0.1.0/24"
  availability_zone = "ap-southeast-1a"

  tags = {
    Name = "App-Private-Subnet-A"
  }
}

# App Private Subnet B
resource "aws_subnet" "app_private_b" {
  vpc_id            = aws_vpc.workload.id
  cidr_block        = "10.0.2.0/24"
  availability_zone = "ap-southeast-1b"

  tags = {
    Name = "App-Private-Subnet-B"
  }
}

# ==========================================
# ၂။ Transit Gateway (TGW)
# ==========================================
resource "aws_ec2_transit_gateway" "main" {
  description                     = "TGW connecting Workload and Egress VPCs"
  auto_accept_shared_attachments  = "enable"
  default_route_table_association = "enable"
  default_route_table_propagation = "enable"

  tags = {
    Name = "Main-TGW"
  }
}

# Workload VPC သို့ TGW လှမ်းချိတ်ခြင်း (Attachment)
resource "aws_ec2_transit_gateway_vpc_attachment" "workload" {
  subnet_ids         = [aws_subnet.app_private_a.id, aws_subnet.app_private_b.id]
  transit_gateway_id = aws_ec2_transit_gateway.main.id
  vpc_id             = aws_vpc.workload.id

  tags = {
    Name = "TGW-Attach-Workload"
  }
}

# ==========================================
# ၃။ Route Table 
# ==========================================
resource "aws_route_table" "workload_private" {
  vpc_id = aws_vpc.workload.id

  route {
    cidr_block         = "0.0.0.0/0"
    transit_gateway_id = aws_ec2_transit_gateway.main.id
  }

  tags = {
    Name = "Workload-Private-RT"
  }
}

# Route Table ကို Subnet နှင့် တွဲဖက်ခြင်း (Association)
resource "aws_route_table_association" "app_a" {
  subnet_id      = aws_subnet.app_private_a.id
  route_table_id = aws_route_table.workload_private.id
}

# ==========================================
# ၄။ Outputs (CloudFormation ၏ Export များနှင့် တူညီပါသည်)
# ==========================================
output "workload_vpc_id" {
  value       = aws_vpc.workload.id
  description = "The ID of the Workload VPC"
}

output "transit_gateway_id" {
  value = aws_ec2_transit_gateway.main.id
}
