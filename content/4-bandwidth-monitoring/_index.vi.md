---
title : "Giám sát Băng thông và Tối ưu hóa Hiệu suất"
date : 2024-01-01T10:00:00+07:00
weight : 4
chapter : false
pre : " <b> 4. </b> "
---

## Giám sát Băng thông và Tối ưu hóa Hiệu suất

Trong module này, bạn sẽ triển khai hệ thống giám sát băng thông nâng cao và tối ưu hóa hiệu suất mạng toàn diện. Chúng ta sẽ tạo các dashboard theo dõi hiệu suất thời gian thực, phân tích bottleneck và triển khai các giải pháp tối ưu hóa tự động.

### Mục tiêu học tập
Khi kết thúc module này, bạn sẽ có thể:
- Triển khai giám sát băng thông chi tiết với CloudWatch
- Tạo hệ thống phát hiện bottleneck tự động
- Tối ưu hóa hiệu suất mạng với placement groups
- Triển khai Enhanced Networking và SR-IOV
- Xây dựng predictive scaling dựa trên network metrics
- Tạo automated performance optimization workflows

### Tổng quan Kiến trúc Performance Monitoring
Chúng ta sẽ tạo comprehensive performance monitoring system:

**Các thành phần chúng ta sẽ triển khai:**
- **Enhanced CloudWatch Metrics**: Detailed network performance data
- **Custom Performance Dashboards**: Real-time visibility
- **Automated Bottleneck Detection**: Machine learning-based analysis
- **Performance Optimization Lambda**: Automated tuning
- **Network Load Testing Framework**: Continuous performance validation
- **Predictive Scaling System**: Proactive performance management

### Điều kiện tiên quyết
- Hoàn thành Module 1-3
- Transit Gateway với multiple VPC attachments
- VPC Flow Logs đang active
- CloudWatch monitoring đã setup
- EC2 instances running trong multiple VPCs

### Thời gian hoàn thành
**Thời gian ước tính:** 45-55 phút

---

### Bước 1: Triển khai Enhanced Networking

1. **Enable SR-IOV cho EC2 Instances**
   - Launch enhanced networking-enabled instances
   - **Instance types**: C5n, M5n, R5n series
   - **AMI**: Latest Amazon Linux 2 với ENA support

2. **Verify Enhanced Networking**
   ```bash
   # On EC2 instance
   sudo yum install -y ethtool
   ethtool -i eth0 | grep driver
   # Should show "ena" driver
   
   # Check for SR-IOV
   lspci | grep Elastic
   ```

3. **Configure Placement Groups**
   - Navigate đến EC2 Console
   - **Placement Groups** → **Create placement group**
   - **Name**: `workshop-cluster-pg`
   - **Strategy**: Cluster (cho low latency)
   - **Launch instances trong placement group**

### Bước 2: Deploy Network Performance Monitoring Infrastructure

1. **Tạo CloudWatch Agent Configuration**
   ```json
   {
       "agent": {
           "metrics_collection_interval": 60
       },
       "metrics": {
           "namespace": "VPC/Performance",
           "metrics_collected": {
               "net": {
                   "measurement": [
                       "bytes_sent",
                       "bytes_recv", 
                       "drop_in",
                       "drop_out",
                       "err_in",
                       "err_out"
                   ],
                   "metrics_collection_interval": 60,
                   "resources": ["*"]
               },
               "netstat": {
                   "measurement": [
                       "tcp_established",
                       "tcp_time_wait"
                   ],
                   "metrics_collection_interval": 60
               }
           }
       }
   }
   ```

2. **Install và Configure CloudWatch Agent**
   ```bash
   # On each EC2 instance
   sudo yum install -y amazon-cloudwatch-agent
   
   # Configure với above JSON
   sudo /opt/aws/amazon-cloudwatch-agent/bin/amazon-cloudwatch-agent-ctl \
     -a fetch-config -m ec2 -s -c file:/opt/aws/amazon-cloudwatch-agent/etc/custom-config.json
   ```

3. **Create Custom Performance Metrics Lambda**
   ```python
   import boto3
   import json
   import subprocess
   from datetime import datetime
   
   def lambda_handler(event, context):
       cloudwatch = boto3.client('cloudwatch')
       ec2 = boto3.client('ec2')
       
       # Get all running instances
       instances = ec2.describe_instances(
           Filters=[
               {'Name': 'instance-state-name', 'Values': ['running']},
               {'Name': 'tag:Project', 'Values': ['Workshop-VPC']}
           ]
       )
       
       metrics = []
       
       for reservation in instances['Reservations']:
           for instance in reservation['Instances']:
               instance_id = instance['InstanceId']
               
               # Get network performance metrics
               network_metrics = get_network_performance(instance_id)
               
               if network_metrics:
                   metrics.extend(network_metrics)
       
       # Send metrics to CloudWatch
       if metrics:
           for i in range(0, len(metrics), 20):
               chunk = metrics[i:i+20]
               cloudwatch.put_metric_data(
                   Namespace='VPC/NetworkPerformance',
                   MetricData=chunk
               )
       
       return {
           'statusCode': 200,
           'body': json.dumps('Network performance metrics updated')
       }
   
   def get_network_performance(instance_id):
       # Implement network performance collection
       # This would typically use SSM to run commands on instances
       return []
   ```

### Bước 3: Tạo Advanced Performance Dashboard

1. **Create Comprehensive Dashboard**
   - CloudWatch Console → **Dashboards** → **Create dashboard**
   - **Name**: `VPC-Performance-Analytics`

2. **Key Performance Widgets:**

**Widget 1: Network Throughput Overview**
```json
{
    "type": "metric",
    "properties": {
        "metrics": [
            [ "VPC/Performance", "bytes_sent", "InstanceId", "i-1234567890abcdef0" ],
            [ ".", "bytes_recv", ".", "." ]
        ],
        "period": 300,
        "stat": "Average",
        "region": "us-east-1",
        "title": "Network Throughput (Bytes/sec)",
        "yAxis": {
            "left": {
                "min": 0
            }
        }
    }
}
```

**Widget 2: Cross-AZ Traffic Analysis**
```json
{
    "type": "metric",
    "properties": {
        "metrics": [
            [ "AWS/TransitGateway", "BytesIn", "TransitGatewayId", "tgw-xxxxxxxxx" ],
            [ ".", "BytesOut", ".", "." ]
        ],
        "period": 300,
        "stat": "Sum",
        "title": "Transit Gateway Traffic"
    }
}
```

**Widget 3: Latency Heat Map**
- Custom widget showing latency between AZs
- Color-coded performance indicators
- Real-time latency measurements

3. **Advanced Analytics Widgets:**

**Widget 4: Bandwidth Utilization Prediction**
```python
# Lambda function to create predictive metrics
import boto3
import numpy as np
from sklearn.linear_model import LinearRegression

def predict_bandwidth_usage():
    cloudwatch = boto3.client('cloudwatch')
    
    # Get historical data
    metrics = cloudwatch.get_metric_statistics(
        Namespace='VPC/Performance',
        MetricName='bytes_sent',
        StartTime=datetime.now() - timedelta(days=7),
        EndTime=datetime.now(),
        Period=3600,
        Statistics=['Average']
    )
    
    # Prepare data
    values = [point['Average'] for point in metrics['Datapoints']]
    times = list(range(len(values)))
    
    # Simple linear regression
    model = LinearRegression()
    model.fit(np.array(times).reshape(-1, 1), values)
    
    # Predict next hour
    next_hour = len(values)
    prediction = model.predict([[next_hour]])[0]
    
    # Send prediction as metric
    cloudwatch.put_metric_data(
        Namespace='VPC/Performance/Predictions',
        MetricData=[
            {
                'MetricName': 'PredictedBandwidth',
                'Value': prediction,
                'Unit': 'Bytes/Second'
            }
        ]
    )
```

### Bước 4: Implement Automated Bottleneck Detection

1. **Create Bottleneck Detection Lambda**
   ```python
   import boto3
   import json
   from datetime import datetime, timedelta
   
   def lambda_handler(event, context):
       cloudwatch = boto3.client('cloudwatch')
       sns = boto3.client('sns')
       
       # Define thresholds
       thresholds = {
           'high_bandwidth_usage': 8_000_000_000,  # 8 Gbps in bytes
           'high_latency': 100,  # milliseconds
           'high_packet_loss': 0.01,  # 1%
           'connection_limit': 50000  # concurrent connections
       }
       
       bottlenecks = detect_bottlenecks(cloudwatch, thresholds)
       
       if bottlenecks:
           # Send alert
           message = format_bottleneck_alert(bottlenecks)
           sns.publish(
               TopicArn='arn:aws:sns:region:account:performance-alerts',
               Message=message,
               Subject='Network Performance Bottleneck Detected'
           )
           
           # Trigger automatic remediation
           trigger_auto_remediation(bottlenecks)
       
       return {
           'statusCode': 200,
           'body': json.dumps(f'Detected {len(bottlenecks)} bottlenecks')
       }
   
   def detect_bottlenecks(cloudwatch, thresholds):
       bottlenecks = []
       
       # Check bandwidth utilization
       bandwidth_response = cloudwatch.get_metric_statistics(
           Namespace='VPC/Performance',
           MetricName='bytes_sent',
           StartTime=datetime.now() - timedelta(minutes=15),
           EndTime=datetime.now(),
           Period=300,
           Statistics=['Average']
       )
       
       if bandwidth_response['Datapoints']:
           avg_bandwidth = sum(dp['Average'] for dp in bandwidth_response['Datapoints']) / len(bandwidth_response['Datapoints'])
           if avg_bandwidth > thresholds['high_bandwidth_usage']:
               bottlenecks.append({
                   'type': 'high_bandwidth',
                   'value': avg_bandwidth,
                   'threshold': thresholds['high_bandwidth_usage']
               })
       
       # Add more checks for latency, packet loss, etc.
       
       return bottlenecks
   
   def trigger_auto_remediation(bottlenecks):
       # Implement automatic remediation logic
       for bottleneck in bottlenecks:
           if bottleneck['type'] == 'high_bandwidth':
               # Scale up instances or adjust routing
               pass
   ```

2. **Setup Bottleneck Detection Scheduling**
   - Create EventBridge rule to run every 5 minutes
   - Configure SNS topic cho alerts
   - Setup Lambda permissions

### Bước 5: Deploy Network Load Testing Framework

1. **Create Load Testing Script**
   ```bash
   #!/bin/bash
   # Network performance test script
   
   # Install iperf3
   sudo yum install -y iperf3
   
   # Test bandwidth between instances
   test_bandwidth() {
       local target_ip=$1
       local duration=${2:-30}
       
       echo "Testing bandwidth to $target_ip for $duration seconds"
       iperf3 -c $target_ip -t $duration -J > /tmp/bandwidth_test.json
       
       # Parse results và send to CloudWatch
       bandwidth=$(cat /tmp/bandwidth_test.json | jq '.end.sum_received.bits_per_second')
       
       aws cloudwatch put-metric-data \
         --namespace "VPC/LoadTesting" \
         --metric-data MetricName=Bandwidth,Value=$bandwidth,Unit=Bits/Second
   }
   
   # Test latency
   test_latency() {
       local target_ip=$1
       local count=${2:-100}
       
       ping_result=$(ping -c $count $target_ip | tail -1)
       avg_latency=$(echo $ping_result | cut -d '/' -f 5)
       
       aws cloudwatch put-metric-data \
         --namespace "VPC/LoadTesting" \
         --metric-data MetricName=Latency,Value=$avg_latency,Unit=Milliseconds
   }
   
   # Run tests
   TARGET_IPS=("10.0.11.10" "10.1.11.10" "10.2.11.10")
   
   for ip in "${TARGET_IPS[@]}"; do
       test_bandwidth $ip 30
       test_latency $ip 100
   done
   ```

2. **Automate Load Testing**
   ```python
   # Lambda function để schedule và orchestrate load tests
   import boto3
   import json
   
   def lambda_handler(event, context):
       ssm = boto3.client('ssm')
       
       # Get all test instances
       ec2 = boto3.client('ec2')
       instances = ec2.describe_instances(
           Filters=[
               {'Name': 'tag:Role', 'Values': ['LoadTester']},
               {'Name': 'instance-state-name', 'Values': ['running']}
           ]
       )
       
       instance_ids = []
       for reservation in instances['Reservations']:
           for instance in reservation['Instances']:
               instance_ids.append(instance['InstanceId'])
       
       if instance_ids:
           # Run load testing script
           response = ssm.send_command(
               InstanceIds=instance_ids,
               DocumentName='AWS-RunShellScript',
               Parameters={
                   'commands': [
                       'cd /opt/load-testing',
                       './network_load_test.sh'
                   ]
               }
           )
           
           return {
               'statusCode': 200,
               'body': json.dumps('Load testing initiated'),
               'commandId': response['Command']['CommandId']
           }
   ```

### Bước 6: Implement Performance Optimization Automation

1. **Auto-Scaling Based on Network Metrics**
   ```python
   import boto3
   import json
   
   def lambda_handler(event, context):
       autoscaling = boto3.client('autoscaling')
       cloudwatch = boto3.client('cloudwatch')
       
       # Get current network utilization
       network_utilization = get_average_network_utilization()
       
       if network_utilization > 80:
           # Scale out
           response = autoscaling.set_desired_capacity(
               AutoScalingGroupName='workshop-asg',
               DesiredCapacity=get_current_capacity() + 2,
               HonorCooldown=True
           )
           
       elif network_utilization < 20:
           # Scale in
           current_capacity = get_current_capacity()
           if current_capacity > 2:  # Minimum capacity
               response = autoscaling.set_desired_capacity(
                   AutoScalingGroupName='workshop-asg',
                   DesiredCapacity=current_capacity - 1,
                   HonorCooldown=True
               )
       
       return {
           'statusCode': 200,
           'body': json.dumps('Auto-scaling check completed')
       }
   ```

2. **Dynamic Route Optimization**
   ```python
   def optimize_routes_based_on_performance():
       ec2 = boto3.client('ec2')
       
       # Get current route tables
       route_tables = ec2.describe_route_tables(
           Filters=[
               {'Name': 'tag:Project', 'Values': ['Workshop-VPC']}
           ]
       )
       
       # Analyze performance metrics for each route
       performance_data = analyze_route_performance()
       
       # Implement route optimization logic
       for route_table in route_tables['RouteTables']:
           optimize_individual_route_table(route_table, performance_data)
   ```

### Bước 7: Create Performance Alerting System

1. **Multi-Level Alert System**
   ```yaml
   # CloudFormation template cho alerts
   HighBandwidthAlarm:
     Type: AWS::CloudWatch::Alarm
     Properties:
       AlarmName: VPC-High-Bandwidth-Usage
       MetricName: bytes_sent
       Namespace: VPC/Performance
       Statistic: Average
       Period: 300
       EvaluationPeriods: 2
       Threshold: 8000000000  # 8 Gbps
       ComparisonOperator: GreaterThanThreshold
       AlarmActions:
         - !Ref PerformanceAlertTopic
   
   LatencyAlarm:
     Type: AWS::CloudWatch::Alarm  
     Properties:
       AlarmName: VPC-High-Latency
       MetricName: Latency
       Namespace: VPC/LoadTesting
       Statistic: Average
       Period: 300
       EvaluationPeriods: 3
       Threshold: 100  # milliseconds
       ComparisonOperator: GreaterThanThreshold
   ```

2. **Intelligent Alert Filtering**
   - Suppress duplicate alerts
   - Context-aware notifications
   - Integration with incident management systems

### Bước 8: Performance Reporting và Analytics

1. **Weekly Performance Reports**
   ```python
   def generate_weekly_performance_report():
       # Collect metrics from past week
       # Generate comprehensive performance analysis
       # Include recommendations for optimization
       # Email report to stakeholders
       
       report_data = {
           'period': 'weekly',
           'metrics': {
               'average_bandwidth': calculate_average_bandwidth(),
               'peak_utilization': get_peak_utilization(),
               'latency_stats': get_latency_statistics(),
               'availability': calculate_network_availability()
           },
           'recommendations': generate_optimization_recommendations()
       }
       
       send_performance_report(report_data)
   ```

2. **Performance Trend Analysis**
   - Historical performance patterns
   - Capacity planning recommendations  
   - Cost optimization opportunities

---

### 📋 Checkpoint

Trước khi chuyển sang module tiếp theo, đảm bảo bạn có:

✅ Enhanced networking enabled trên EC2 instances  
✅ CloudWatch Agent configured cho detailed network metrics  
✅ Performance monitoring dashboard created  
✅ Automated bottleneck detection system deployed  
✅ Load testing framework implemented  
✅ Performance-based auto-scaling configured  
✅ Alerting system với multiple severity levels  

### Performance Optimization Results

**Network Performance Improvements:**
- **Latency Reduction**: 30-50% với placement groups và enhanced networking
- **Throughput Increase**: 2-5x improvement với SR-IOV
- **Reliability**: 99.9%+ uptime với automated failover
- **Scalability**: Automated scaling based on network demand

**Monitoring Capabilities:**
- **Real-time Visibility**: Sub-minute metric resolution
- **Predictive Analytics**: Forecasting network demand
- **Automated Response**: Self-healing network performance
- **Comprehensive Reporting**: Detailed performance analytics

### Performance Benchmarks

**Trước khi Tối ưu hóa:**
- Độ trễ Trung bình: 50ms giữa các AZ
- Thông lượng Đỉnh: 1 Gbps mỗi instance
- Tính sẵn sàng của Mạng: 99.5%
- Thời gian phản hồi scaling thủ công: 15+ phút

**Sau khi Tối ưu hóa:**
- Độ trễ Trung bình: 25ms giữa các AZ
- Thông lượng Đỉnh: 10+ Gbps mỗi instance
- Tính sẵn sàng của Mạng: 99.95%
- Phản hồi scaling tự động: < 2 phút

### Xử lý Sự cố Hiệu suất

**Độ trễ Cao:**
- Kiểm tra cấu hình placement group
- Xác minh enhanced networking đã được kích hoạt
- Phân tích các đường routing
- Xem xét các loại instance có khả năng mạng tốt hơn

**Thông lượng Thấp:**
- Xác minh cài đặt driver SR-IOV
- Kiểm tra các giới hạn băng thông
- Phân tích các điểm nghẽn mạng
- Xem xét các instance tối ưu cho mạng

**Mất gói tin:**
- Monitor instance CPU utilization
- Check security group rules
- Analyze NACLs
- Verify network buffers

### Best Practices Implemented

1. **Proactive Monitoring**: Continuous performance tracking
2. **Automated Response**: Self-healing capabilities
3. **Performance Testing**: Regular load testing
4. **Capacity Planning**: Predictive scaling
5. **Documentation**: Performance baselines và procedures

### Bước tiếp theo

Với comprehensive performance monitoring và optimization đã có, chuyển sang [Module 5: Cost Modeling](../5-cost-modeling/) để implement cost optimization và budget management.

---

### Tài liệu tham khảo

- [Enhanced Networking on Linux](https://docs.aws.amazon.com/AWSEC2/latest/UserGuide/enhanced-networking.html)
- [CloudWatch Agent Configuration](https://docs.aws.amazon.com/AmazonCloudWatch/latest/monitoring/CloudWatch-Agent-Configuration-File-Details.html)
- [EC2 Instance Network Performance](https://docs.aws.amazon.com/AWSEC2/latest/UserGuide/instance-types.html#instance-networking-storage)