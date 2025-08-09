---
title : "Tối ưu hóa Routing và Transit Gateway"
date : 2024-01-01T10:00:00+07:00
weight : 3
chapter : false
pre : " <b> 3. </b> "
---

## Tối ưu hóa Routing và Transit Gateway

Trong module này, bạn sẽ triển khai kiến trúc routing nâng cao với AWS Transit Gateway để tối ưu hóa hiệu suất mạng, giảm độ trễ và cải thiện khả năng mở rộng. Chúng ta sẽ tạo hệ thống routing thông minh với load balancing và failover tự động.

### Mục tiêu học tập
Khi kết thúc module này, bạn sẽ có thể:
- Triển khai AWS Transit Gateway với cấu hình tối ưu
- Thiết lập routing policies và route propagation
- Tối ưu hóa inter-VPC communication
- Tạo Multi-AZ routing với high availability
- Triển khai traffic segmentation và security policies
- Monitoring và troubleshooting routing issues

### Tổng quan Kiến trúc Transit Gateway
Chúng ta sẽ tạo hub-and-spoke architecture với intelligent routing:

**Các thành phần chúng ta sẽ triển khai:**
- **Transit Gateway**: Central routing hub
- **Route Tables**: Segmented routing policies  
- **VPC Attachments**: Optimized VPC connections
- **VPN Connections**: Hybrid cloud connectivity
- **Direct Connect Gateway**: Dedicated network connections
- **Peering Connections**: Cross-region connectivity

### Điều kiện tiên quyết
- Hoàn thành Module 1-2
- VPC với Flow Logs monitoring
- Multiple VPCs hoặc khả năng tạo additional VPCs
- Hiểu biết về IP routing và BGP basics

### Thời gian hoàn thành
**Thời gian ước tính:** 40-50 phút

---

### Bước 1: Tạo Additional VPC để Demonstrate Multi-VPC Routing

1. **Tạo Second VPC**
   - Navigate đến VPC Console
   - **Create VPC** → **VPC only**
   - **Name tag**: `Workshop-VPC-2`
   - **IPv4 CIDR**: `10.1.0.0/16`
   - **Create VPC**

2. **Tạo Subnets cho VPC-2**
   - **Public Subnet**: `10.1.1.0/24` trong AZ-a
   - **Private Subnet**: `10.1.11.0/24` trong AZ-a
   - Tạo Internet Gateway và attach
   - Configure route tables tương tự Module 1

3. **Tạo Third VPC (Optional)**
   - **Name**: `Workshop-Shared-Services`
   - **CIDR**: `10.2.0.0/16`
   - **Purpose**: Shared services như DNS, monitoring
   - Single AZ setup cho demo

### Bước 2: Tạo và Cấu hình Transit Gateway

1. **Tạo Transit Gateway**
   - Navigate đến VPC Console → **Transit Gateways**
   - **Create Transit Gateway**
   - **Name tag**: `Workshop-TGW`
   - **Description**: Central routing hub cho workshop
   - **Amazon side ASN**: 64512 (hoặc unique ASN)

2. **Advanced Configuration**
   - **Auto accept shared attachments**: Enable
   - **Default route table association**: Enable  
   - **Default route table propagation**: Enable
   - **DNS support**: Enable
   - **Multicast support**: Disable (unless needed)

3. **Verify Transit Gateway Creation**
   - Wait for status to become "Available"
   - Note Transit Gateway ID for future reference

### Bước 3: Attach VPCs đến Transit Gateway

1. **Attach Workshop-VPC (Original)**
   - **Transit Gateway Attachments** → **Create attachment**
   - **Name tag**: `Workshop-VPC-Attachment`
   - **Transit Gateway ID**: Select Workshop-TGW
   - **Attachment type**: VPC
   - **VPC ID**: Workshop-VPC
   - **Subnet IDs**: Chọn 1 private subnet từ mỗi AZ

2. **Attach Workshop-VPC-2**
   - Similar process
   - **Name**: `Workshop-VPC-2-Attachment`
   - **Subnets**: Private subnets from VPC-2

3. **Attach Shared Services VPC**
   - **Name**: `Shared-Services-Attachment`
   - Configure tương tự

### Bước 4: Tạo Custom Route Tables

1. **Tạo Production Route Table**
   - **Transit Gateway Route Tables** → **Create route table**
   - **Name**: `Production-RT`
   - **Description**: Route table cho production workloads

2. **Tạo Development Route Table**
   - **Name**: `Development-RT`
   - **Purpose**: Isolated routing cho development

3. **Tạo Shared Services Route Table**
   - **Name**: `Shared-Services-RT`
   - **Purpose**: Central services accessible by all

### Bước 5: Configure Route Table Associations

1. **Associate Production RT**
   - Select `Production-RT`
   - **Associations** tab → **Create association**
   - **Choose attachment**: Workshop-VPC-Attachment

2. **Associate Development RT**
   - Select `Development-RT`
   - Associate với Workshop-VPC-2-Attachment

3. **Associate Shared Services RT**
   - Associate với Shared-Services-Attachment

### Bước 6: Configure Route Propagation

1. **Production Route Propagation**
   - Select Production-RT
   - **Propagations** tab → **Create propagation**
   - **Choose attachments**: 
     - Shared-Services-Attachment (allow access to shared services)
     - Workshop-VPC-Attachment (own routes)

2. **Development Route Propagation**
   - Similar cho Development-RT
   - Enable access to shared services
   - Optionally isolate from production

3. **Shared Services Route Propagation**
   - Propagate to tất cả environments
   - This allows shared services to reach all VPCs

### Bước 7: Tạo Static Routes cho Advanced Routing

1. **Create Targeted Routes**
   - Select Production-RT
   - **Routes** tab → **Create route**
   - **CIDR**: `10.2.0.0/16` (Shared services)
   - **Choose attachment**: Shared-Services-Attachment

2. **Internet Access Routes**
   - Để VPCs access internet through NAT Gateway
   - Route `0.0.0.0/0` to appropriate VPC attachment

3. **Cross-Environment Communication**
   - Selective routes giữa Production và Development
   - Based on security requirements

### Bước 8: Optimize VPC Route Tables

1. **Update VPC Route Tables để Use Transit Gateway**
   - Trong mỗi VPC, update private route tables
   - Add route cho cross-VPC communication
   - **Destination**: Other VPC CIDRs
   - **Target**: Transit Gateway ID

2. **Example Route Configuration:**
   ```
   Workshop-VPC Private RT:
   - 10.1.0.0/16 → tgw-xxxxxxxxx (to reach VPC-2)
   - 10.2.0.0/16 → tgw-xxxxxxxxx (to reach Shared Services)
   - 0.0.0.0/0 → nat-xxxxxxxxx (internet access)
   ```

3. **Remove VPC Peering Routes** (if any)
   - Clean up any existing peering connections
   - Transit Gateway provides better scalability

### Bước 9: Deploy Test Infrastructure

1. **Launch Test EC2 Instances**
   - 1 instance trong mỗi VPC's private subnet
   - **AMI**: Amazon Linux 2
   - **Instance type**: t3.micro
   - **Security Group**: Allow ICMP và SSH từ VPC CIDRs

2. **Configure Security Groups cho Cross-VPC Access**
   ```json
   {
       "SecurityGroupRules": [
           {
               "IpProtocol": "icmp",
               "CidrIp": "10.0.0.0/8",
               "Description": "ICMP from RFC1918 networks"
           },
           {
               "IpProtocol": "tcp",
               "FromPort": 22,
               "ToPort": 22,
               "CidrIp": "10.0.0.0/8",
               "Description": "SSH from RFC1918 networks"
           }
       ]
   }
   ```

3. **Test Connectivity**
   - SSH vào instances
   - Test ping between VPCs
   - Verify routing paths with traceroute

### Bước 10: Advanced Routing Optimization

1. **BGP Route Optimization**
   - Configure AS path prepending cho preferred paths
   - Set up route priorities với MED attributes
   - Implement route filtering

2. **Load Balancing Configuration**
   - ECMP (Equal Cost Multi-Path) routing
   - Configure multiple paths cho redundancy
   - Traffic distribution based on bandwidth

3. **Implement Route Monitoring**
   ```python
   import boto3
   
   def monitor_transit_gateway_routes():
       ec2 = boto3.client('ec2')
       
       # Get Transit Gateway route tables
       response = ec2.describe_transit_gateway_route_tables()
       
       for rt in response['TransitGatewayRouteTables']:
           rt_id = rt['TransitGatewayRouteTableId']
           
           # Get routes
           routes = ec2.search_transit_gateway_routes(
               TransitGatewayRouteTableId=rt_id,
               Filters=[
                   {
                       'Name': 'state',
                       'Values': ['active', 'blackhole']
                   }
               ]
           )
           
           # Analyze routes
           for route in routes['Routes']:
               if route['State'] == 'blackhole':
                   print(f"Blackhole route detected: {route}")
                   # Send alert
   ```

### Bước 11: Implement High Availability Routing

1. **Multi-AZ Transit Gateway Attachments**
   - Ensure attachments span multiple AZs
   - Configure redundant routing paths
   - Test failover scenarios

2. **Health Check Integration**
   - Implement route health checks
   - Automatic failover với Route 53 health checks
   - Integration với CloudWatch alarms

3. **Disaster Recovery Routing**
   - Cross-region Transit Gateway peering
   - Automated DR route activation
   - Backup connectivity paths

### Bước 12: Performance Monitoring và Tuning

1. **Transit Gateway Metrics**
   - Monitor connection counts
   - Track bandwidth utilization
   - Analyze latency metrics

2. **Network Performance Analysis**
   ```python
   import boto3
   from datetime import datetime, timedelta
   
   def analyze_transit_gateway_performance():
       cloudwatch = boto3.client('cloudwatch')
       
       # Get Transit Gateway metrics
       end_time = datetime.utcnow()
       start_time = end_time - timedelta(hours=1)
       
       response = cloudwatch.get_metric_statistics(
           Namespace='AWS/TransitGateway',
           MetricName='BytesIn',
           Dimensions=[
               {
                   'Name': 'TransitGatewayId',
                   'Value': 'tgw-xxxxxxxxx'
               }
           ],
           StartTime=start_time,
           EndTime=end_time,
           Period=300,
           Statistics=['Average', 'Maximum']
       )
       
       return response
   ```

3. **Route Optimization Recommendations**
   - Identify suboptimal routing paths
   - Recommend direct connections
   - Cost optimization analysis

---

### 📋 Checkpoint

Trước khi chuyển sang module tiếp theo, đảm bảo bạn có:

✅ Transit Gateway created và configured  
✅ Multiple VPCs attached với proper subnets  
✅ Custom route tables với appropriate associations  
✅ Route propagation configured correctly  
✅ Cross-VPC connectivity tested và verified  
✅ Performance monitoring implemented  
✅ High availability routing configured  

### Kiến trúc Routing Hoàn thành

```
                    Transit Gateway
                         |
        +----------------+----------------+
        |                |                |
   Workshop-VPC    Workshop-VPC-2   Shared-Services
   (10.0.0.0/16)   (10.1.0.0/16)    (10.2.0.0/16)
        |                |                |
   Production-RT    Development-RT   Shared-RT
   
Route Tables:
- Production-RT: Access to Shared Services only
- Development-RT: Access to Shared Services + limited production
- Shared-RT: Access to all environments
```

### Performance Benefits

**Routing Efficiency:**
- **Reduced Hops**: Direct Transit Gateway routing
- **Lower Latency**: Optimized path selection  
- **Higher Throughput**: ECMP load balancing
- **Better Redundancy**: Multi-path routing

**Operational Benefits:**
- **Simplified Management**: Central routing control
- **Scalability**: Easy addition of new VPCs
- **Security**: Granular traffic control
- **Cost Optimization**: Efficient data transfer paths

### Troubleshooting

**Routing Issues:**
- Verify route table associations
- Check route propagation settings  
- Confirm security group rules
- Validate CIDR block overlaps

**Performance Problems:**
- Monitor Transit Gateway metrics
- Analyze traffic patterns
- Check for routing loops
- Verify bandwidth limitations

**Connectivity Problems:**
- Test with simple ping/telnet
- Use VPC Flow Logs để analyze traffic
- Check NACLs và security groups
- Verify DNS resolution

### Best Practices Implemented

1. **Segmentation**: Separate route tables cho different environments
2. **Security**: Least privilege routing policies
3. **Monitoring**: Comprehensive visibility into routing
4. **Automation**: Automated failover và recovery
5. **Documentation**: Clear routing architecture documentation

### Bước tiếp theo

Với optimized routing architecture đã có, chuyển sang [Module 4: Bandwidth Monitoring](../4-bandwidth-monitoring/) để implement advanced performance monitoring và optimization.

---

### Tài liệu tham khảo

- [Transit Gateway User Guide](https://docs.aws.amazon.com/vpc/latest/tgw/)
- [Transit Gateway Routing](https://docs.aws.amazon.com/vpc/latest/tgw/tgw-route-tables.html)
- [VPC Routing Best Practices](https://docs.aws.amazon.com/vpc/latest/userguide/route-table-options.html)
