---
title : "Resource Cleanup"
date : 2024-01-01T10:00:00+07:00
weight : 7
chapter : false
pre : " <b> 7. </b> "
---

## Resource Cleanup

To avoid ongoing charges after completing this workshop, it's important to properly clean up all AWS resources that were created during the exercises.

{{% notice warning %}}
**Important**: Follow the cleanup steps in the correct order to avoid dependency issues. Some resources must be deleted before others due to AWS dependency requirements.
{{% /notice %}}

### Estimated Cost Savings
By cleaning up these resources, you'll avoid:
- **EC2 Instance charges**: ~$0.10-0.50 per hour depending on instance type
- **NAT Gateway charges**: ~$0.045 per hour + data processing fees  
- **VPC Endpoint charges**: ~$0.01 per hour per endpoint
- **CloudWatch Log storage**: ~$0.50 per GB per month
- **Elastic IP charges**: ~$0.005 per hour for unused IPs

---

## Step-by-Step Cleanup Process

### Step 1: Terminate EC2 Instances

**1.1 Stop and Terminate Test Instances:**

Navigate to **EC2 Dashboard > Instances**:

1. Select all test instances created during the workshop
2. **Actions** > **Instance State** > **Stop** (wait for instances to stop)
3. **Actions** > **Instance State** > **Terminate**
4. Confirm termination by typing "terminate" when prompted

**CLI Method:**
```bash
# List instances in your VPC
aws ec2 describe-instances --filters Name=vpc-id,Values=vpc-12345678 --query 'Reservations[*].Instances[*].[InstanceId,State.Name]' --output table

# Terminate specific instances
aws ec2 terminate-instances --instance-ids i-1234567890abcdef0 i-0987654321fedcba0
```

**1.2 Wait for Termination:**
- Wait until all instances show "terminated" status
- This may take 2-3 minutes

---

### Step 2: Delete Load Balancers (if created)

**2.1 Application Load Balancer:**
1. Navigate to **EC2 Dashboard > Load Balancers**
2. Select workshop load balancer
3. **Actions** > **Delete**
4. Confirm deletion

**2.2 Target Groups:**
1. Navigate to **EC2 Dashboard > Target Groups**
2. Select workshop target groups
3. **Actions** > **Delete**

---

### Step 3: Remove VPC Endpoints

**3.1 Delete VPC Endpoints:**

Navigate to **VPC Dashboard > Endpoints**:

1. Select all endpoints created during the workshop:
   - S3 Gateway Endpoint
   - EC2 Interface Endpoint  
   - CloudWatch Interface Endpoint
   - Any other service endpoints
2. **Actions** > **Delete VPC endpoints**
3. Type "delete" to confirm

**CLI Method:**
```bash
# List VPC endpoints
aws ec2 describe-vpc-endpoints --filters Name=vpc-id,Values=vpc-12345678

# Delete VPC endpoints
aws ec2 delete-vpc-endpoint --vpc-endpoint-id vpce-12345678abcdef01
```

---

### Step 4: Delete NAT Gateways

{{% notice info %}}
**Important**: NAT Gateways continue to incur charges even when not in use. Delete them promptly to avoid unnecessary costs.
{{% /notice %}}

**4.1 Delete NAT Gateways:**

Navigate to **VPC Dashboard > NAT Gateways**:

1. Select NAT Gateway created in public subnet
2. **Actions** > **Delete NAT gateway**
3. Type "delete" to confirm
4. **Wait 5-10 minutes** for deletion to complete

**4.2 Release Elastic IP Addresses:**

Navigate to **EC2 Dashboard > Elastic IPs**:

1. Select Elastic IP that was attached to NAT Gateway
2. **Actions** > **Release Elastic IP address**
3. Confirm release

**CLI Method:**
```bash
# List NAT Gateways
aws ec2 describe-nat-gateways --filter Name=vpc-id,Values=vpc-12345678

# Delete NAT Gateway
aws ec2 delete-nat-gateway --nat-gateway-id nat-12345678abcdef01

# List and release Elastic IPs
aws ec2 describe-addresses --filters Name=domain,Values=vpc
aws ec2 release-address --allocation-id eipalloc-12345678
```

---

### Step 5: Delete Security Groups

**5.1 Delete Custom Security Groups:**

Navigate to **VPC Dashboard > Security Groups**:

1. **DO NOT DELETE** the default security group
2. Select custom security groups created during workshop:
   - Web-Server-SG
   - Database-SG
   - ALB-SG
   - Any other custom security groups
3. **Actions** > **Delete security groups**

{{% notice warning %}}
**Note**: You cannot delete a security group that is referenced by another security group. If you encounter errors, check for cross-references and delete in the correct order.
{{% /notice %}}

---

### Step 6: Remove CloudWatch Resources

**6.1 Delete CloudWatch Alarms:**

Navigate to **CloudWatch Dashboard > Alarms**:

1. Select all workshop-related alarms:
   - High-Bandwidth-Usage
   - NAT-Gateway-Bandwidth-Alert
   - VPC-Endpoint-Usage
   - Any custom alarms created
2. **Actions** > **Delete**

**6.2 Delete CloudWatch Dashboards:**

Navigate to **CloudWatch Dashboard > Dashboards**:

1. Select workshop dashboards:
   - VPC-Network-Performance
   - Cost-Monitoring
   - Any custom dashboards
2. **Actions** > **Delete dashboard**

**6.3 Delete Log Groups:**

Navigate to **CloudWatch Dashboard > Log groups**:

1. Select workshop log groups:
   - `/aws/vpc/flowlogs`
   - `/aws/lambda/cost-monitoring`
   - Any custom log groups
2. **Actions** > **Delete log group**

**CLI Method:**
```bash
# Delete CloudWatch alarms
aws cloudwatch delete-alarms --alarm-names "High-Bandwidth-Usage" "NAT-Gateway-Bandwidth-Alert"

# Delete log groups
aws logs delete-log-group --log-group-name "/aws/vpc/flowlogs"

# Delete dashboards
aws cloudwatch delete-dashboards --dashboard-names "VPC-Network-Performance"
```

---

### Step 7: Delete Lambda Functions (if created)

**7.1 Delete Lambda Functions:**

Navigate to **Lambda Dashboard > Functions**:

1. Select workshop-related functions:
   - cost-monitoring-function
   - bandwidth-response-function
   - Any automation functions created
2. **Actions** > **Delete**
3. Type "delete" to confirm

**7.2 Delete IAM Roles (if created for Lambda):**

Navigate to **IAM Dashboard > Roles**:

1. Select Lambda execution roles created for workshop
2. **Delete role**

---

### Step 8: Remove Network ACLs (if modified)

**8.1 Reset Custom Network ACLs:**

Navigate to **VPC Dashboard > Network ACLs**:

1. If you modified the default NACL, reset rules to default settings
2. If you created custom NACLs:
   - Remove subnet associations first
   - Then delete the custom NACL

---

### Step 9: Delete Subnets

**9.1 Delete Subnets:**

Navigate to **VPC Dashboard > Subnets**:

1. Select all subnets created during workshop:
   - Public-Subnet-AZ1
   - Private-Subnet-AZ1
   - Public-Subnet-AZ2 (if created)
   - Private-Subnet-AZ2 (if created)
2. **Actions** > **Delete subnet**

**CLI Method:**
```bash
# List subnets
aws ec2 describe-subnets --filters Name=vpc-id,Values=vpc-12345678

# Delete subnets
aws ec2 delete-subnet --subnet-id subnet-12345678abcdef01
```

---

### Step 10: Delete Route Tables

**10.1 Delete Custom Route Tables:**

Navigate to **VPC Dashboard > Route tables**:

1. **DO NOT DELETE** the main route table
2. Select custom route tables:
   - Public-Route-Table
   - Private-Route-Table-AZ1
   - Any other custom route tables
3. **Actions** > **Delete route table**

---

### Step 11: Delete Internet Gateway

**11.1 Detach and Delete Internet Gateway:**

Navigate to **VPC Dashboard > Internet Gateways**:

1. Select the Internet Gateway attached to your workshop VPC
2. **Actions** > **Detach from VPC**
3. Select your VPC and confirm detachment
4. After detachment completes: **Actions** > **Delete internet gateway**

**CLI Method:**
```bash
# Detach Internet Gateway
aws ec2 detach-internet-gateway --internet-gateway-id igw-12345678 --vpc-id vpc-12345678

# Delete Internet Gateway
aws ec2 delete-internet-gateway --internet-gateway-id igw-12345678
```

---

### Step 12: Delete VPC

**12.1 Delete the VPC:**

Navigate to **VPC Dashboard > Your VPCs**:

1. Select the workshop VPC (e.g., "Workshop-VPC")
2. **Actions** > **Delete VPC**
3. Type "delete" to confirm

**CLI Method:**
```bash
# Delete VPC
aws ec2 delete-vpc --vpc-id vpc-12345678
```

---

## Verification Steps

### Confirm All Resources Are Deleted

1. **VPC Dashboard**: Verify no workshop VPCs remain
2. **EC2 Dashboard**: Verify no workshop instances or load balancers remain  
3. **CloudWatch**: Verify no workshop dashboards or alarms remain
4. **Billing Dashboard**: Check for any ongoing charges

### Check AWS Billing

Navigate to **AWS Billing Dashboard**:

1. **Cost Explorer** > **Daily costs**
2. Filter by service (EC2, VPC, CloudWatch)
3. Verify charges have stopped for deleted resources

{{% notice info %}}
**Note**: Some charges (like CloudWatch log storage) may continue for a few hours after deletion as AWS processes the final billing period.
{{% /notice %}}

---

## Common Cleanup Issues and Solutions

### Issue 1: Cannot Delete Security Group
**Error**: "has a dependent object"
**Solution**: Check for:
- EC2 instances still referencing the security group
- Other security groups referencing this one
- Load balancers using the security group

### Issue 2: Cannot Delete Subnet
**Error**: "has dependencies"
**Solution**: Ensure you've deleted:
- All EC2 instances in the subnet
- NAT Gateways in the subnet  
- Load balancers in the subnet
- VPC endpoints using the subnet

### Issue 3: Cannot Delete VPC
**Error**: "has dependencies"  
**Solution**: Verify deletion of:
- All subnets
- Internet Gateway (detached and deleted)
- NAT Gateways
- VPC endpoints
- Custom route tables
- Custom security groups
- Custom NACLs

---

## Cost Verification

After cleanup completion, you should see:
- **Immediate cost reduction** for hourly resources (EC2, NAT Gateway)
- **Gradual cost reduction** for storage-based resources (CloudWatch Logs)
- **Zero ongoing charges** for workshop resources within 24 hours

### Final Billing Check
- Review next month's bill to confirm no unexpected charges
- Set up billing alerts if not already configured
- Consider AWS Budgets for ongoing cost monitoring

---

## Cleanup Automation Script

For future workshops, you can automate cleanup with this script:

```bash
#!/bin/bash
# Workshop cleanup automation script

VPC_ID="vpc-12345678"  # Replace with your VPC ID

echo "Starting VPC workshop cleanup..."

# Terminate instances
echo "Terminating EC2 instances..."
INSTANCES=$(aws ec2 describe-instances --filters Name=vpc-id,Values=$VPC_ID Name=instance-state-name,Values=running,stopped --query 'Reservations[*].Instances[*].InstanceId' --output text)
if [ ! -z "$INSTANCES" ]; then
    aws ec2 terminate-instances --instance-ids $INSTANCES
    echo "Waiting for instances to terminate..."
    aws ec2 wait instance-terminated --instance-ids $INSTANCES
fi

# Delete VPC endpoints
echo "Deleting VPC endpoints..."
aws ec2 describe-vpc-endpoints --filters Name=vpc-id,Values=$VPC_ID --query 'VpcEndpoints[*].VpcEndpointId' --output text | xargs -n1 aws ec2 delete-vpc-endpoint --vpc-endpoint-id

# Delete NAT gateways
echo "Deleting NAT gateways..."
aws ec2 describe-nat-gateways --filter Name=vpc-id,Values=$VPC_ID --query 'NatGateways[*].NatGatewayId' --output text | xargs -n1 aws ec2 delete-nat-gateway --nat-gateway-id

echo "Cleanup initiated. Please verify completion in AWS Console."
```

---

## Summary

By completing these cleanup steps, you have:
✅ **Terminated** all workshop EC2 instances  
✅ **Deleted** VPC endpoints and NAT Gateways  
✅ **Removed** custom security groups and route tables  
✅ **Cleaned up** CloudWatch alarms and dashboards  
✅ **Deleted** the workshop VPC and all components  
✅ **Stopped** ongoing AWS charges for workshop resources

**Estimated cleanup time**: 15-20 minutes  
**Cost savings**: $50-200 per month (depending on resources used)

{{% notice tip %}}
**Best Practice**: Always clean up workshop and test resources promptly to avoid unexpected charges. Consider setting up AWS Budgets with alerts for ongoing cost monitoring.
{{% /notice %}}
