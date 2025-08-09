---
title : "VPC Flow Logs và CloudWatch Monitoring"
date : 2024-01-01T10:00:00+07:00
weight : 2
chapter : false
pre : " <b> 2. </b> "
---

## VPC Flow Logs và CloudWatch Monitoring

Trong module này, bạn sẽ triển khai VPC Flow Logs toàn diện để giám sát lưu lượng mạng và thiết lập CloudWatch monitoring nâng cao. Chúng ta sẽ tạo hệ thống giám sát, phân tích và cảnh báo để đảm bảo hiệu suất và bảo mật mạng tối ưu.

### Mục tiêu học tập
Khi kết thúc module này, bạn sẽ có thể:
- Triển khai VPC Flow Logs với cấu hình tối ưu
- Thiết lập CloudWatch Logs và Metrics tùy chỉnh
- Tạo dashboard giám sát mạng toàn diện
- Xây dựng hệ thống cảnh báo thông minh
- Phân tích các mẫu lưu lượng và phát hiện bất thường
- Tự động hóa phản hồi với các sự kiện mạng

### Tổng quan Kiến trúc Giám sát
Chúng ta sẽ tạo hệ thống giám sát mạng cấp doanh nghiệp:

**Các thành phần chúng ta sẽ triển khai:**
- **VPC Flow Logs**: Thu thập dữ liệu lưu lượng chi tiết
- **CloudWatch Logs**: Lưu trữ và truy vấn logs tập trung
- **CloudWatch Metrics**: Custom metrics cho phân tích
- **CloudWatch Dashboards**: Visualization và monitoring
- **CloudWatch Alarms**: Intelligent alerting system
- **Lambda Processors**: Automated log analysis và response

### Điều kiện tiên quyết
- Hoàn thành Module 1: VPC Setup
- VPC với public và private subnets
- IAM permissions cho CloudWatch và VPC
- Hiểu biết cơ bản về IP networking

### Thời gian hoàn thành
**Thời gian ước tính:** 35-45 phút

---

### Bước 1: Tạo IAM Role cho VPC Flow Logs

1. **Tạo IAM Role**
   - Điều hướng đến IAM Console
   - **Roles** → **Create role**
   - **Trusted entity**: AWS service
   - **Service**: VPC Flow Logs

2. **Attach Policy**
   ```json
   {
       "Version": "2012-10-17",
       "Statement": [
           {
               "Effect": "Allow",
               "Action": [
                   "logs:CreateLogGroup",
                   "logs:CreateLogStream",
                   "logs:PutLogEvents"
               ],
               "Resource": "*"
           }
       ]
   }
   ```

3. **Đặt tên Role**
   - **Role name**: `VPCFlowLogsRole`
   - **Description**: Role để gửi VPC Flow Logs tới CloudWatch

### Bước 2: Tạo CloudWatch Log Group

1. **Tạo Log Group**
   - Điều hướng đến CloudWatch Console
   - **Logs** → **Log groups** → **Create log group**
   - **Log group name**: `/aws/vpc/flowlogs`
   - **Retention setting**: 30 days (hoặc theo yêu cầu compliance)

2. **Cấu hình Log Group Settings**
   - **KMS encryption**: Optional (recommended for production)
   - **Export destination**: S3 bucket nếu cần archive dài hạn

### Bước 3: Kích hoạt VPC Flow Logs

1. **Kích hoạt cho VPC**
   - Quay lại VPC Console
   - Chọn VPC `Workshop-VPC`
   - **Actions** → **Create flow log**

2. **Cấu hình Flow Log Settings**
   - **Resources**: VPC
   - **Filter**: All traffic (Accept và Reject)
   - **Destination**: Send to CloudWatch Logs
   - **Destination log group**: `/aws/vpc/flowlogs`
   - **IAM role**: `VPCFlowLogsRole`
   - **Log record format**: AWS default format

3. **Advanced Configuration (Optional)**
   - **Log format**: Custom format nếu cần thêm fields
   ```
   ${srcaddr} ${dstaddr} ${srcport} ${dstport} ${protocol} ${packets} ${bytes} ${windowstart} ${windowend} ${action}
   ```
   - **Aggregation interval**: 1 minute cho real-time monitoring

### Bước 4: Kích hoạt Flow Logs cho Subnets

1. **Flow Logs cho Public Subnets**
   - Chọn public subnets
   - **Actions** → **Create flow log**
   - Sử dụng same configuration như VPC
   - **Tag**: `Type=Public-Subnet-Logs`

2. **Flow Logs cho Private Subnets**
   - Tương tự cho private subnets
   - **Tag**: `Type=Private-Subnet-Logs`

### Bước 5: Tạo CloudWatch Custom Metrics

1. **Tạo Lambda Function cho Log Processing**
   - Navigate đến Lambda Console
   - **Create function** → **Author from scratch**
   - **Function name**: `VPCFlowLogProcessor`
   - **Runtime**: Python 3.9

2. **Lambda Code cho Metric Generation**
```python
import json
import boto3
import gzip
import base64
from datetime import datetime

def lambda_handler(event, context):
    cloudwatch = boto3.client('cloudwatch')
    
    # Decode CloudWatch Logs event
    compressed_payload = base64.b64decode(event['awslogs']['data'])
    uncompressed_payload = gzip.decompress(compressed_payload)
    log_data = json.loads(uncompressed_payload)
    
    metrics = []
    
    for log_event in log_data['logEvents']:
        message = log_event['message']
        
        # Parse VPC Flow Log format
        fields = message.strip().split(' ')
        if len(fields) >= 14:
            srcaddr = fields[0]
            dstaddr = fields[1]
            srcport = fields[2]
            dstport = fields[3]
            protocol = fields[4]
            packets = int(fields[5]) if fields[5] != '-' else 0
            bytes_transferred = int(fields[6]) if fields[6] != '-' else 0
            action = fields[13]
            
            # Create custom metrics
            metrics.extend([
                {
                    'MetricName': 'PacketsTransferred',
                    'Value': packets,
                    'Unit': 'Count',
                    'Dimensions': [
                        {'Name': 'Action', 'Value': action},
                        {'Name': 'Protocol', 'Value': protocol}
                    ]
                },
                {
                    'MetricName': 'BytesTransferred',
                    'Value': bytes_transferred,
                    'Unit': 'Bytes',
                    'Dimensions': [
                        {'Name': 'Action', 'Value': action},
                        {'Name': 'Protocol', 'Value': protocol}
                    ]
                }
            ])
    
    # Send metrics to CloudWatch
    if metrics:
        # Split into chunks of 20 (CloudWatch limit)
        for i in range(0, len(metrics), 20):
            chunk = metrics[i:i+20]
            cloudwatch.put_metric_data(
                Namespace='VPC/FlowLogs',
                MetricData=chunk
            )
    
    return {
        'statusCode': 200,
        'body': json.dumps('Metrics processed successfully')
    }
```

3. **Cấu hình Lambda Trigger**
   - **Add trigger** → **CloudWatch Logs**
   - **Log group**: `/aws/vpc/flowlogs`
   - **Filter pattern**: Leave empty để process tất cả logs

### Bước 6: Tạo CloudWatch Dashboard

1. **Tạo VPC Monitoring Dashboard**
   - CloudWatch Console → **Dashboards** → **Create dashboard**
   - **Dashboard name**: `VPC-Network-Monitoring`

2. **Thêm Widgets chính:**

**Widget 1: Network Traffic Overview**
- **Type**: Line chart
- **Metrics**: VPC/FlowLogs BytesTransferred, PacketsTransferred
- **Period**: 5 minutes
- **Statistic**: Sum

**Widget 2: Accepted vs Rejected Traffic**
- **Type**: Pie chart  
- **Metrics**: VPC/FlowLogs PacketsTransferred grouped by Action
- **Show**: Percentage

**Widget 3: Protocol Distribution**
- **Type**: Bar chart
- **Metrics**: VPC/FlowLogs BytesTransferred grouped by Protocol
- **Top protocols**: TCP, UDP, ICMP

**Widget 4: Top Talkers**
- **Type**: Number widget
- **Custom query**: Top source/destination IPs by bytes

3. **Advanced Widgets:**

**Widget 5: Network Anomaly Detection**
```json
{
    "type": "metric",
    "properties": {
        "metrics": [
            [ "VPC/FlowLogs", "BytesTransferred", { "stat": "Average" } ],
            [ "AWS/Lambda", "Duration", "FunctionName", "VPCFlowLogProcessor" ]
        ],
        "period": 300,
        "stat": "Average",
        "region": "us-east-1",
        "title": "Network Activity & Processing"
    }
}
```

### Bước 7: Thiết lập CloudWatch Alarms

1. **High Traffic Alarm**
   - **Alarm name**: `VPC-High-Network-Traffic`
   - **Metric**: VPC/FlowLogs BytesTransferred
   - **Threshold**: > 1 GB trong 5 minutes
   - **Action**: SNS notification

2. **Rejected Traffic Spike Alarm**
   - **Alarm name**: `VPC-High-Rejected-Traffic`
   - **Metric**: VPC/FlowLogs PacketsTransferred (Action=REJECT)
   - **Threshold**: > 1000 packets trong 5 minutes
   - **Action**: SNS + Lambda response function

3. **Unusual Protocol Activity**
   - Monitor for protocols khác thường
   - Threshold based on historical baseline

### Bước 8: Tạo Log Insights Queries

1. **Các Query hữu ích cho VPC Flow Logs:**

**Top 10 Source IPs by bytes:**
```
fields @timestamp, srcaddr, bytes
| filter action = "ACCEPT"
| stats sum(bytes) as total_bytes by srcaddr
| sort total_bytes desc
| limit 10
```

**Rejected connections by destination port:**
```
fields @timestamp, dstport, srcaddr
| filter action = "REJECT"
| stats count() as rejected_count by dstport
| sort rejected_count desc
```

**Unusual traffic patterns:**
```
fields @timestamp, srcaddr, dstaddr, bytes, packets
| filter bytes > 1000000 or packets > 10000
| sort @timestamp desc
```

2. **Lưu Queries như Saved Queries**
   - CloudWatch Logs → **Insights**
   - Save frequently used queries
   - Schedule automated queries

### Bước 9: Thiết lập Automated Response

1. **Tạo Security Response Lambda**
```python
import boto3
import json

def lambda_handler(event, context):
    ec2 = boto3.client('ec2')
    
    # Parse CloudWatch Alarm
    message = json.loads(event['Records'][0]['Sns']['Message'])
    
    if 'High-Rejected-Traffic' in message['AlarmName']:
        # Analyze rejected traffic patterns
        # Potentially update Security Groups
        
        # Example: Block suspicious IP
        suspicious_ip = extract_ip_from_logs(message)
        
        if suspicious_ip:
            response = ec2.authorize_security_group_ingress(
                GroupId='sg-xxxxxxxxx',  # Security group ID
                IpPermissions=[
                    {
                        'IpProtocol': '-1',
                        'IpRanges': [
                            {
                                'CidrIp': f"{suspicious_ip}/32",
                                'Description': 'Blocked by automated response'
                            }
                        ]
                    }
                ]
            )
    
    return {
        'statusCode': 200,
        'body': json.dumps('Automated response executed')
    }

def extract_ip_from_logs(alarm_message):
    # Logic to extract suspicious IP from log analysis
    # This would integrate with your log processing
    return None
```

### Bước 10: Performance Analysis và Optimization

1. **Phân tích Network Performance**
   - Identify bandwidth bottlenecks
   - Cross-AZ traffic costs
   - NAT Gateway utilization

2. **Cost Optimization Insights**
   - Data transfer patterns
   - VPC Endpoint opportunities
   - Right-sizing recommendations

---

### 📋 Checkpoint

Trước khi chuyển sang module tiếp theo, đảm bảo bạn có:

✅ VPC Flow Logs enabled cho VPC và subnets  
✅ CloudWatch Log Group đang nhận flow logs  
✅ Lambda function processing logs và creating custom metrics  
✅ CloudWatch Dashboard hiển thị network metrics  
✅ Alarms configured cho unusual activity  
✅ Log Insights queries saved cho analysis  
✅ Automated response functions deployed  

### Troubleshooting

**Flow Logs không xuất hiện:**
- Kiểm tra IAM role permissions
- Verify log group configuration
- Check VPC Flow Logs status

**Lambda function lỗi:**
- Kiểm tra CloudWatch Logs cho Lambda
- Verify trigger configuration
- Check IAM permissions cho Lambda

**Custom metrics không hiển thị:**
- Verify namespace spelling
- Check metric dimensions
- Confirm Lambda is processing logs successfully

### Monitoring Best Practices

1. **Log Retention**: Balance cost vs. compliance requirements
2. **Sampling**: Use appropriate sampling rates cho high-volume environments  
3. **Filtering**: Focus on relevant traffic patterns
4. **Alerting**: Avoid alert fatigue với smart thresholds
5. **Automation**: Implement graduated response procedures

### Kết quả Thu được

**Visibility Improvements:**
- **Real-time Traffic Monitoring**: Complete network visibility
- **Security Insights**: Automated threat detection
- **Performance Metrics**: Network bottleneck identification
- **Cost Awareness**: Data transfer cost visibility

**Operational Benefits:**
- **Proactive Alerting**: Early warning systems
- **Automated Response**: Immediate threat mitigation
- **Historical Analysis**: Trend identification và capacity planning
- **Compliance**: Audit trail và security compliance

### Bước tiếp theo

Với comprehensive network monitoring đã có, chuyển sang [Module 3: Routing Optimization](../3-routing-optimization/) để tối ưu hóa network routing và transit gateway configurations.

---

### Tài liệu tham khảo

- [VPC Flow Logs User Guide](https://docs.aws.amazon.com/vpc/latest/userguide/flow-logs.html)
- [CloudWatch Logs User Guide](https://docs.aws.amazon.com/AmazonCloudWatch/latest/logs/)
- [CloudWatch Insights Query Syntax](https://docs.aws.amazon.com/AmazonCloudWatch/latest/logs/CWL_QuerySyntax.html)
