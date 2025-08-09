---
title : "VPC Setup and Configuration"
date : 2024-01-01T10:00:00+07:00
weight : 1
chapter : false
pre : " <b> 1. </b> "
---

## VPC Setup and Configuration

In this module, you will create a foundational VPC infrastructure that serves as the backbone for your AWS resources. This includes setting up subnets, internet gateways, and route tables following AWS best practices.

### Learning Objectives
By the end of this module, you will be able to:
- Design a scalable VPC architecture
- Create public and private subnets across multiple Availability Zones
- Configure Internet Gateway and NAT Gateway for internet connectivity
- Set up proper routing tables and security groups
- Understand VPC networking fundamentals



**Components we'll create:**
- **VPC**: A virtual network dedicated to your AWS account
- **Public Subnets**: For resources that need direct internet access
- **Private Subnets**: For backend resources requiring additional security
- **Internet Gateway**: Enables communication between VPC and internet
- **NAT Gateway**: Allows private subnet resources to access internet
- **Route Tables**: Controls traffic routing within the VPC
- **Security Groups**: Virtual firewalls for EC2 instances

### Prerequisites
- AWS Account with administrative permissions
- Basic understanding of IP addressing and CIDR notation
- Familiarity with AWS Console navigation

### Time to Complete
**Estimated time:** 30-45 minutes

---

### Step 1: Create the VPC

1. **Open the VPC Console**
   - Navigate to the [VPC Console](https://console.aws.amazon.com/vpc/)
   - Ensure you are in your desired AWS region
   - Click **"Create VPC"**

2. **Configure VPC**
   - Select **"VPC only"** for full configuration control
   - **Name tag**: `Workshop-VPC`
   - **IPv4 CIDR block**: `10.0.0.0/16`
   - **IPv6 CIDR block**: No IPv6 CIDR block
   - **Tenancy**: Default
   - Click **"Create VPC"**

{{% notice info %}}
The CIDR block `10.0.0.0/16` provides 65,536 IP addresses, which is suitable for most workshops and small to medium deployments.
{{% /notice %}}

### Step 2: Create Subnets

We'll create 4 subnets across 2 Availability Zones:

**Public Subnets:**
- **Public Subnet 1**: `10.0.1.0/24` in AZ-a
- **Public Subnet 2**: `10.0.2.0/24` in AZ-b

**Private Subnets:**
- **Private Subnet 1**: `10.0.11.0/24` in AZ-a  
- **Private Subnet 2**: `10.0.12.0/24` in AZ-b

1. **Create Public Subnet 1:**
   - In VPC Console, select **"Subnets"** from sidebar
   - Click **"Create subnet"**
   - Select the `Workshop-VPC` you just created
   - **Subnet name**: `Public-Subnet-1`
   - **Availability Zone**: Select first AZ (e.g., us-east-1a)
   - **IPv4 CIDR block**: `10.0.1.0/24`
   - Click **"Create subnet"**

2. **Repeat for remaining subnets:**
   - Create Public Subnet 2: `10.0.2.0/24` in different AZ
   - Create Private Subnet 1: `10.0.11.0/24` in first AZ  
   - Create Private Subnet 2: `10.0.12.0/24` in second AZ

### Step 3: Create and Configure Internet Gateway

1. **Create Internet Gateway:**
   - In VPC Console, select **"Internet Gateways"** from sidebar
   - Click **"Create internet gateway"**
   - **Name tag**: `Workshop-IGW`
   - Click **"Create internet gateway"**

2. **Attach Internet Gateway to VPC:**
   - After creation, click **"Actions"** → **"Attach to VPC"**
   - Select `Workshop-VPC`
   - Click **"Attach internet gateway"**

### Step 4: Create Route Tables

1. **Create Public Route Table:**
   - In VPC Console, select **"Route Tables"** from sidebar
   - Click **"Create route table"**
   - **Name tag**: `Public-RT`
   - **VPC**: Select `Workshop-VPC`
   - Click **"Create route table"**

2. **Create Private Route Table:**
   - **Name tag**: `Private-RT`
   - **VPC**: `Workshop-VPC`
   - Click **"Create route table"**

### Step 5: Configure Routes

1. **Configure Public Route Table:**
   - Select `Public-RT` route table
   - Click **"Routes"** tab → **"Edit routes"**
   - Click **"Add route"**
   - **Destination**: `0.0.0.0/0`
   - **Target**: Select Internet Gateway (`Workshop-IGW`)
   - Click **"Save changes"**

2. **Private Route Table:**
   - Leave as default for now (we'll add NAT Gateway route later)

### Step 6: Associate Subnets with Route Tables

1. **Associate Public Subnets:**
   - Select `Public-RT` route table
   - Click **"Subnet associations"** tab → **"Edit subnet associations"**
   - Select both Public Subnets (Public-Subnet-1 and Public-Subnet-2)
   - Click **"Save associations"**

2. **Associate Private Subnets:**
   - Select `Private-RT` route table
   - Click **"Subnet associations"** tab → **"Edit subnet associations"**
   - Select both Private Subnets
   - Click **"Save associations"**

### Step 7: Create NAT Gateway (Optional)

For complete setup with private subnet internet access:

1. **Create NAT Gateway:**
   - In VPC Console, select **"NAT Gateways"** from sidebar
   - Click **"Create NAT Gateway"**
   - **Name**: `Workshop-NAT-GW`
   - **Subnet**: Select one of your Public Subnets
   - **Connectivity type**: Public
   - **Elastic IP allocation ID**: Click **"Allocate Elastic IP"**
   - Click **"Create NAT Gateway"**

2. **Update Private Route Table:**
   - Go back to `Private-RT` route table
   - Click **"Routes"** tab → **"Edit routes"**
   - Click **"Add route"**
   - **Destination**: `0.0.0.0/0`
   - **Target**: Select NAT Gateway (`Workshop-NAT-GW`)
   - Click **"Save changes"**

{{% notice tip %}}
Use VPC Wizard for quick setup, or manual setup to understand each component.
{{% /notice %}}

### Step 8: Verify Your Setup

After creation is complete, verify the following components were created:

1. **VPC Dashboard Overview:**
   - 1 VPC
   - 1 Internet Gateway
   - 2 NAT Gateways
   - 4 Subnets
   - 4 Route Tables
   - Default Security Group

2. **Test Connectivity:**
   - Public subnets should have routes to Internet Gateway
   - Private subnets should have routes to NAT Gateway
   - All subnets should be able to communicate within the VPC

### Troubleshooting Common Issues

**Issue: NAT Gateway creation failed**
- **Solution**: Ensure you have Elastic IP addresses available in your account
- Check service limits and quotas

**Issue: Subnets not created in expected AZs**
- **Solution**: Some regions have limited AZ availability
- Manually adjust AZ selection if needed

**Issue: Route table associations incorrect**
- **Solution**: Verify public subnets associate with public route table
- Confirm private subnets associate with private route tables

---

### 📋 Checkpoint

Before proceeding to the next module, ensure you have:

✅ Created a VPC with CIDR `10.0.0.0/16`  
✅ Set up 2 public subnets and 2 private subnets  
✅ Configured Internet Gateway and NAT Gateways  
✅ Verified route table associations  
✅ Confirmed all resources are in the correct AZs

### Next Steps

Now that your VPC infrastructure is ready, proceed to [Module 2: VPC Flow Logs](../2-flow-logs/) where you'll implement comprehensive network monitoring and logging.

---

### Additional Resources

- [AWS VPC User Guide](https://docs.aws.amazon.com/vpc/latest/userguide/)
- [VPC Best Practices](https://docs.aws.amazon.com/vpc/latest/userguide/vpc-security-best-practices.html)
- [CIDR Block Planning](https://docs.aws.amazon.com/vpc/latest/userguide/VPC_Subnets.html#vpc-subnet-basics)
