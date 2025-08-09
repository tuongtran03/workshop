---
title : "Bandwidth Monitoring Setup"
date : 2024-01-01T10:00:00+07:00
weight : 4
chapter : false
pre : " <b> 4. </b> "
---

## Bandwidth Monitoring Setup

Comprehensive bandwidth monitoring is essential for optimizing network performance, managing costs, and ensuring service quality. This module covers setting up real-time network monitoring, performance metrics, and automated alerting systems.

### Learning Objectives
By the end of this module, you will be able to:
- Implement comprehensive bandwidth monitoring across your VPC
- Set up CloudWatch metrics for network performance tracking
- Create custom dashboards for network visibility
- Configure automated alerts for bandwidth thresholds
- Analyze network performance patterns and trends
- Optimize network resources based on monitoring data



**Monitoring Components:**
- **CloudWatch Metrics**: Built-in AWS network metrics
- **Enhanced Monitoring**: Detailed per-instance metrics
- **Custom Metrics**: Application-specific monitoring
- **VPC Flow Logs**: Traffic analysis and patterns
- **Third-party Tools**: Advanced monitoring solutions

### Prerequisites
- Completed Module 1: VPC Setup
- Completed Module 2: Flow Logs Implementation
- Completed Module 3: Routing Optimization
- Basic understanding of network performance metrics
- Familiarity with CloudWatch services

### Time to Complete
**Estimated time:** 40-45 minutes

---

### Step 1: Enable Enhanced Monitoring

**Configure EC2 Detailed Monitoring:**

1. **Launch Test Instances** (if not already present):
   - Create EC2 instances in public and private subnets
   - Enable detailed monitoring at launch
   - **Instance types**: Use network-optimized instances (e.g., c5n.large)

2. **Enable Enhanced Networking:**
   - For supported instance types, enhanced networking is enabled by default
   - Verify SR-IOV is enabled: `aws ec2 describe-instance-attribute --instance-id i-1234567890abcdef0 --attribute sriovNetSupport`

### Step 2: Configure CloudWatch Network Metrics

**Key Network Metrics to Monitor:**

1. **EC2 Instance Metrics:**
   - **NetworkIn**: Bytes received by instance
   - **NetworkOut**: Bytes transmitted by instance
   - **NetworkPacketsIn**: Packets received
   - **NetworkPacketsOut**: Packets transmitted

2. **NAT Gateway Metrics:**
   - **BytesInFromDestination**: Data from internet to VPC
   - **BytesInFromSource**: Data from VPC to internet
   - **BytesOutToDestination**: Responses to VPC
   - **BytesOutToSource**: Responses to internet
   - **ActiveConnectionCount**: Current connections
   - **ConnectionAttemptCount**: Connection attempts
   - **ConnectionEstablishedCount**: Successful connections
   - **ErrorPortAllocation**: Port allocation errors
   - **IdleTimeoutCount**: Idle timeout occurrences
   - **PacketsDropCount**: Dropped packets

3. **VPC Metrics:**
   - Monitor through VPC Flow Logs aggregation
   - Custom CloudWatch metrics from log analysis

### Step 3: Create Custom CloudWatch Metrics

**Set up Custom Metrics from VPC Flow Logs:**

1. **Create CloudWatch Insights Queries for Metrics:**

   **Bandwidth Utilization Query:**
   ```sql
   fields @timestamp, bytes, srcaddr, dstaddr
   | filter action = "ACCEPT"
   | stats sum(bytes) as total_bytes by bin(5m)
   | sort @timestamp desc
   ```

   **Top Bandwidth Consumers:**
   ```sql
   fields @timestamp, srcaddr, dstaddr, bytes
   | filter action = "ACCEPT"
   | stats sum(bytes) as bandwidth by srcaddr
   | sort bandwidth desc
   | limit 10
   ```

2. **Create Custom Metric Filters:**

   **High Bandwidth Usage Filter:**
   - **Log Group**: `/aws/vpc/flowlogs`
   - **Filter Pattern**: `[version, account, eni, source, destination, srcport, destport="443", protocol="6", packets>100, bytes>1000000, windowstart, windowend, action="ACCEPT", flowlogstatus]`
   - **Metric Name**: `HighBandwidthConnections`
   - **Metric Namespace**: `VPC/FlowLogs`
   - **Metric Value**: `$bytes`

### Step 4: Set Up Network Performance Dashboard

1. **Create CloudWatch Dashboard:**
   - Navigate to CloudWatch > Dashboards
   - **Dashboard name**: `VPC-Network-Performance`

2. **Add Key Widgets:**

   **Network Throughput Widget:**
   ```json
   {
     "metrics": [
       [ "AWS/EC2", "NetworkIn", "InstanceId", "i-1234567890abcdef0" ],
       [ ".", "NetworkOut", ".", "." ]
     ],
     "view": "timeSeries",
     "stacked": false,
     "region": "us-east-1",
     "title": "EC2 Network Throughput",
     "period": 300
   }
   ```

   **NAT Gateway Metrics Widget:**
   ```json
   {
     "metrics": [
       [ "AWS/NatGateway", "BytesInFromSource", "NatGatewayId", "nat-1234567890abcdef0" ],
       [ ".", "BytesOutToDestination", ".", "." ]
     ],
     "view": "timeSeries",
     "region": "us-east-1",
     "title": "NAT Gateway Traffic"
   }
   ```

   **Connection Count Widget:**
   ```json
   {
     "metrics": [
       [ "AWS/NatGateway", "ActiveConnectionCount", "NatGatewayId", "nat-1234567890abcdef0" ],
       [ ".", "ConnectionAttemptCount", ".", "." ]
     ],
     "view": "timeSeries",
     "region": "us-east-1",
     "title": "NAT Gateway Connections"
   }
   ```

### Step 5: Configure Bandwidth Alerts

**Create CloudWatch Alarms:**

1. **High Bandwidth Usage Alarm:**
   - **Metric**: EC2 NetworkOut
   - **Threshold**: > 100 MB in 5 minutes
   - **Comparison**: Greater than threshold
   - **Datapoints**: 2 out of 3
   - **Action**: SNS notification

2. **NAT Gateway Bandwidth Alert:**
   - **Metric**: NAT Gateway BytesOutToDestination
   - **Threshold**: > 1 GB per hour
   - **Action**: Email notification and Lambda function

3. **Connection Limit Alert:**
   - **Metric**: NAT Gateway ActiveConnectionCount
   - **Threshold**: > 80% of limit (varies by instance type)
   - **Action**: Auto-scaling trigger or alert

**Example Alarm Configuration:**
```bash
aws cloudwatch put-metric-alarm \
  --alarm-name "High-Bandwidth-Usage" \
  --alarm-description "Alert when bandwidth exceeds threshold" \
  --metric-name NetworkOut \
  --namespace AWS/EC2 \
  --statistic Sum \
  --period 300 \
  --threshold 104857600 \
  --comparison-operator GreaterThanThreshold \
  --dimensions Name=InstanceId,Value=i-1234567890abcdef0 \
  --evaluation-periods 2 \
  --alarm-actions arn:aws:sns:us-east-1:123456789012:bandwidth-alerts
```

### Step 6: Implement Network Performance Testing

**Set up Automated Performance Tests:**

1. **Deploy Performance Testing Tools:**
   - **iperf3**: For bandwidth and throughput testing
   - **ping/traceroute**: For latency and path analysis
   - **netstat**: For connection monitoring

2. **Create Performance Test Scripts:**

   **Bandwidth Test Script:**
   ```bash
   #!/bin/bash
   # bandwidth-test.sh
   
   # Test bandwidth between subnets
   iperf3 -c 10.0.2.10 -t 60 -i 5 -f M
   
   # Log results to CloudWatch
   aws logs put-log-events \
     --log-group-name "/aws/vpc/performance-tests" \
     --log-stream-name "bandwidth-tests" \
     --log-events timestamp=$(date +%s000),message="Bandwidth test completed"
   ```

3. **Schedule Regular Performance Tests:**
   - Use CloudWatch Events/EventBridge to run tests
   - Store results in CloudWatch Logs
   - Create metrics from test results

### Step 7: Advanced Network Analysis

**Implement Traffic Pattern Analysis:**

1. **Create Flow Logs Analysis Queries:**

   **Peak Usage Analysis:**
   ```sql
   fields @timestamp, bytes, srcaddr, dstaddr
   | filter action = "ACCEPT"
   | stats sum(bytes) as total_bytes by bin(1h)
   | sort @timestamp desc
   ```

   **Protocol Distribution:**
   ```sql
   fields protocol, bytes
   | filter action = "ACCEPT"
   | stats sum(bytes) as total_bytes by protocol
   | sort total_bytes desc
   ```

2. **Set up Trend Analysis:**
   - Weekly/monthly bandwidth patterns
   - Seasonal traffic variations
   - Growth trending for capacity planning

### Step 8: Cost-Based Bandwidth Monitoring

**Monitor Bandwidth-Related Costs:**

1. **Data Transfer Cost Tracking:**
   - Internet Gateway data transfer
   - NAT Gateway data processing
   - Inter-AZ data transfer
   - CloudFront vs direct transfer costs

2. **Create Cost Optimization Alerts:**

   **High Data Transfer Cost Alert:**
   ```json
   {
     "MetricName": "EstimatedCharges",
     "Namespace": "AWS/Billing",
     "Dimensions": [
       {
         "Name": "ServiceName",
         "Value": "AmazonEC2"
       },
       {
         "Name": "LinkedAccount",
         "Value": "123456789012"
       }
     ],
     "Statistic": "Maximum",
     "Threshold": 100.0,
     "ComparisonOperator": "GreaterThanThreshold"
   }
   ```

### Step 9: Automated Response and Scaling

**Implement Auto-Response to Bandwidth Events:**

1. **Lambda Function for Bandwidth Response:**
   ```python
   import boto3
   import json
   
   def lambda_handler(event, context):
       """
       Respond to high bandwidth usage alerts
       """
       
       # Parse CloudWatch alarm
       alarm_data = json.loads(event['Records'][0]['Sns']['Message'])
       
       if alarm_data['NewStateValue'] == 'ALARM':
           # Implement response actions:
           # 1. Scale NAT Gateway instances
           # 2. Adjust instance types
           # 3. Enable traffic shaping
           # 4. Send detailed notifications
           
           response = handle_bandwidth_alarm(alarm_data)
           return response
   ```

2. **Automated Optimization Actions:**
   - Scale EC2 instances based on network utilization
   - Adjust NAT Gateway configurations
   - Implement traffic shaping policies
   - Trigger cost optimization workflows

---

### 📋 Checkpoint

Before proceeding to the next module, ensure you have:

✅ Configured enhanced monitoring for all network resources  
✅ Created comprehensive CloudWatch dashboard  
✅ Set up bandwidth usage alerts and notifications  
✅ Implemented performance testing automation  
✅ Created custom metrics from VPC Flow Logs  
✅ Configured cost-based monitoring alerts

### Next Steps

With comprehensive bandwidth monitoring in place, proceed to [Module 5: Cost Modeling](../5-cost-modeling/) where you'll implement advanced cost analysis and optimization strategies.

---

### Additional Resources

- [Amazon CloudWatch Metrics for Amazon EC2](https://docs.aws.amazon.com/AWSEC2/latest/UserGuide/viewing_metrics_with_cloudwatch.html)
- [NAT Gateway CloudWatch Metrics](https://docs.aws.amazon.com/vpc/latest/userguide/vpc-nat-gateway-cloudwatch.html)
- [Network Performance Monitoring Best Practices](https://docs.aws.amazon.com/wellarchitected/latest/performance-efficiency-pillar/monitor-your-resources.html)
- [VPC Flow Logs Analysis](https://docs.aws.amazon.com/vpc/latest/userguide/flow-logs-cwl.html)
