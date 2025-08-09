---
title : "VPC Flow Logs Implementation"
date : 2024-01-01T10:00:00+07:00
weight : 2
chapter : false
pre : " <b> 2. </b> "
---

## VPC Flow Logs Implementation

VPC Flow Logs capture information about IP traffic going to and from network interfaces in your VPC. This data is essential for network monitoring, security analysis, and troubleshooting connectivity issues.

### Learning Objectives
By the end of this module, you will be able to:
- Configure VPC Flow Logs for comprehensive network monitoring
- Set up CloudWatch Logs for flow log storage and analysis
- Create custom log formats for specific monitoring needs
- Use VPC Flow Logs for security analysis and troubleshooting
- Set up automated alerts for suspicious network activity

### What are VPC Flow Logs?

VPC Flow Logs capture network traffic metadata including:
- Source and destination IP addresses
- Source and destination ports
- Protocol (TCP/UDP/ICMP)
- Number of packets and bytes
- Time stamps
- Accept/reject decisions



### Prerequisites
- Completed Module 1: VPC Setup
- Understanding of network protocols and port numbers
- Basic knowledge of CloudWatch services

### Time to Complete
**Estimated time:** 25-30 minutes

---

### Step 1: Create IAM Role for Flow Logs

VPC Flow Logs need permissions to write to CloudWatch Logs.

1. **Create IAM Role:**
   - Navigate to [IAM Console](https://console.aws.amazon.com/iam/)
   - Click **"Roles"** > **"Create role"**
   - **Trusted entity**: AWS Service
   - **Service**: VPC - Flow Logs
   - **Use case**: VPC - Flow Logs

2. **Attach Policy:**
   - The role automatically gets the required policy: `flowlogsRole`
   - **Role name**: `VPCFlowLogsRole`
   - Click **"Create role"**

### Step 2: Create CloudWatch Log Group

1. **Navigate to CloudWatch:**
   - Open [CloudWatch Console](https://console.aws.amazon.com/cloudwatch/)
   - Click **"Logs"** > **"Log groups"**

2. **Create Log Group:**
   - Click **"Create log group"**
   - **Log group name**: `/aws/vpc/flowlogs`
   - **Retention**: 30 days (for cost optimization)
   - Click **"Create"**

{{% notice info %}}
Log retention settings directly impact your CloudWatch costs. For production environments, consider longer retention periods based on compliance requirements.
{{% /notice %}}

### Step 3: Enable VPC Flow Logs

1. **Navigate to VPC Console:**
   - Go to [VPC Console](https://console.aws.amazon.com/vpc/)
   - Select your **Workshop-VPC**

2. **Create Flow Log:**
   - In the VPC details page, scroll to **"Flow logs"** tab
   - Click **"Create flow log"**

3. **Configure Flow Log:**
   - **Filter**: All traffic (Accept and Reject)
   - **Destination**: Send to CloudWatch Logs
   - **Destination log group**: `/aws/vpc/flowlogs`
   - **IAM role**: `VPCFlowLogsRole`
   - **Log format**: AWS default format

### Step 4: Custom Log Format (Optional)

For advanced monitoring, create a custom log format:

1. **Custom Format String:**
   ```
   ${version} ${account-id} ${interface-id} ${srcaddr} ${dstaddr} ${srcport} ${dstport} ${protocol} ${packets} ${bytes} ${windowstart} ${windowend} ${action} ${flow-log-status}
   ```

2. **Benefits of Custom Format:**
   - Include specific fields you need
   - Reduce log volume and costs
   - Optimize for your analysis tools

### Step 5: Enable Flow Logs for Subnets and ENIs

1. **Subnet-level Flow Logs:**
   - Navigate to **"Subnets"** in VPC Console
   - Select a subnet
   - **Actions** > **"Create flow log"**
   - Configure similar to VPC-level logs

2. **ENI-level Flow Logs:**
   - Go to **EC2 Console** > **"Network Interfaces"**
   - Select an ENI
   - **Actions** > **"Create flow log"**

{{% notice tip %}}
**Hierarchy**: VPC-level logs capture all traffic. Subnet and ENI-level logs provide more granular monitoring but generate more log entries.
{{% /notice %}}

### Step 6: Verify Flow Logs

1. **Check Flow Log Status:**
   - Return to VPC Console > Your VPC > Flow logs tab
   - Status should show **"Active"**
   - **Delivery status** should be **"SUCCESS"**

2. **View Logs in CloudWatch:**
   - Navigate to CloudWatch > Log groups > `/aws/vpc/flowlogs`
   - You should see log streams being created
   - Click on a log stream to view traffic data

### Step 7: Analyze Flow Log Data

**Sample Flow Log Entry:**
```
2 123456789012 eni-1234567890abcdef0 10.0.1.5 10.0.2.10 443 32768 6 20 4249 1418530010 1418530070 ACCEPT OK
```

**Field Breakdown:**
- `2`: Version
- `123456789012`: Account ID
- `eni-1234567890abcdef0`: Network Interface ID
- `10.0.1.5`: Source IP
- `10.0.2.10`: Destination IP
- `443`: Source port (HTTPS)
- `32768`: Destination port
- `6`: Protocol (TCP)
- `20`: Number of packets
- `4249`: Number of bytes
- Timestamps and action

### Step 8: Create CloudWatch Insights Queries

Use CloudWatch Insights for advanced log analysis:

1. **Top Talkers Query:**
   ```sql
   fields @timestamp, srcaddr, dstaddr, bytes
   | filter action = "ACCEPT"
   | stats sum(bytes) as total_bytes by srcaddr, dstaddr
   | sort total_bytes desc
   | limit 20
   ```

2. **Rejected Traffic Analysis:**
   ```sql
   fields @timestamp, srcaddr, dstaddr, srcport, dstport, protocol
   | filter action = "REJECT"
   | stats count() as reject_count by srcaddr, dstaddr, dstport
   | sort reject_count desc
   ```

3. **Security Group Analysis:**
   ```sql
   fields @timestamp, srcaddr, dstaddr, action, protocol, dstport
   | filter srcaddr not like /^10\./
   | filter action = "REJECT"
   | stats count() as external_rejects by srcaddr, dstport
   | sort external_rejects desc
   ```

### Step 9: Set Up CloudWatch Alarms

Create alarms for security monitoring:

1. **High Reject Rate Alarm:**
   - **Metric**: Custom metric from Flow Logs
   - **Condition**: Reject rate > 1000 per hour
   - **Action**: Send SNS notification

2. **Unusual Traffic Pattern:**
   - Monitor for traffic spikes
   - Set thresholds based on baseline patterns

### Troubleshooting Flow Logs

**Issue: No log data appearing**
- **Check**: IAM role permissions
- **Verify**: Log group exists and is correctly named
- **Confirm**: Flow log is in "Active" status

**Issue: High CloudWatch costs**
- **Solution**: Adjust log retention period
- **Optimize**: Use custom log format with fewer fields
- **Filter**: Enable flow logs only for critical resources

---

### 📋 Checkpoint

Before proceeding to the next module, ensure you have:

✅ Created IAM role for VPC Flow Logs  
✅ Set up CloudWatch Log Group  
✅ Enabled VPC Flow Logs for your VPC  
✅ Verified log data is appearing in CloudWatch  
✅ Tested CloudWatch Insights queries  
✅ Created at least one CloudWatch alarm

### Next Steps

With comprehensive network monitoring in place, proceed to [Module 3: Routing Optimization](../3-routing-optimization/) where you'll optimize network traffic flow and performance.

---

### Additional Resources

- [VPC Flow Logs User Guide](https://docs.aws.amazon.com/vpc/latest/userguide/flow-logs.html)
- [CloudWatch Insights for VPC Flow Logs](https://docs.aws.amazon.com/AmazonCloudWatch/latest/logs/AnalyzingLogData.html)
- [Flow Logs Troubleshooting](https://docs.aws.amazon.com/vpc/latest/userguide/flow-logs-troubleshooting.html)
