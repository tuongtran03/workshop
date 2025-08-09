---
title : "Dọn dẹp Tài nguyên"
date : 2024-01-01T10:00:00+07:00
weight : 7
chapter : false
pre : " <b> 7. </b> "
---

## Dọn dẹp Tài nguyên

Để tránh phát sinh chi phí sau khi hoàn thành workshop, điều quan trọng là phải dọn dẹp đúng cách tất cả tài nguyên AWS đã tạo trong các bài tập.

{{% notice warning %}}
**Quan trọng**: Thực hiện các bước dọn dẹp theo đúng thứ tự để tránh các vấn đề phụ thuộc. Một số tài nguyên phải được xóa trước khi xóa các tài nguyên khác do yêu cầu phụ thuộc của AWS.
{{% /notice %}}

### Ước tính Tiết kiệm Chi phí
Bằng cách dọn dẹp các tài nguyên này, bạn sẽ tránh:
- **Phí EC2 Instance**: ~$0.10-0.50 mỗi giờ tùy thuộc vào loại instance
- **Phí NAT Gateway**: ~$0.045 mỗi giờ + phí xử lý dữ liệu
- **Phí VPC Endpoint**: ~$0.01 mỗi giờ mỗi endpoint
- **Lưu trữ CloudWatch Log**: ~$0.50 mỗi GB mỗi tháng
- **Phí Elastic IP**: ~$0.005 mỗi giờ cho IP không sử dụng

---

## Quy trình Dọn dẹp Từng bước

### Bước 1: Kết thúc EC2 Instances

**1.1 Dừng và Kết thúc Test Instances:**

Điều hướng đến **EC2 Dashboard > Instances**:

1. Chọn tất cả test instances đã tạo trong workshop
2. **Actions** > **Instance State** > **Stop** (chờ instances dừng)
3. **Actions** > **Instance State** > **Terminate**
4. Xác nhận terminate bằng cách gõ "terminate" khi được nhắc

**Phương pháp CLI:**
```bash
# Liệt kê instances trong VPC của bạn
aws ec2 describe-instances --filters Name=vpc-id,Values=vpc-12345678 --query 'Reservations[*].Instances[*].[InstanceId,State.Name]' --output table

# Terminate các instances cụ thể
aws ec2 terminate-instances --instance-ids i-1234567890abcdef0 i-0987654321fedcba0
```

**1.2 Chờ Termination:**
- Chờ cho đến khi tất cả instances hiển thị trạng thái "terminated"
- Quá trình này có thể mất 2-3 phút

### Bước 2: Xóa Load Balancers (nếu đã tạo)

**2.1 Application/Network Load Balancers:**

1. Điều hướng đến **EC2 > Load Balancers**
2. Chọn load balancers đã tạo trong workshop
3. **Actions** > **Delete**
4. Xác nhận xóa

**CLI Method:**
```bash
# Liệt kê load balancers
aws elbv2 describe-load-balancers

# Xóa load balancer
aws elbv2 delete-load-balancer --load-balancer-arn arn:aws:elasticloadbalancing:region:account:loadbalancer/app/my-load-balancer/1234567890123456
```

### Bước 3: Xóa VPC Endpoints

**3.1 Xóa Gateway và Interface Endpoints:**

1. Điều hướng đến **VPC > Endpoints**
2. Chọn tất cả endpoints đã tạo
3. **Actions** > **Delete VPC endpoint**
4. Xác nhận xóa

**CLI Method:**
```bash
# Liệt kê VPC endpoints
aws ec2 describe-vpc-endpoints --filters Name=vpc-id,Values=vpc-12345678

# Xóa endpoint
aws ec2 delete-vpc-endpoint --vpc-endpoint-id vpce-12345678
```

**3.2 Chờ Endpoint Deletion:**
- Endpoints có thể mất vài phút để xóa hoàn toàn
- Đợi trước khi tiếp tục với các bước khác

**Phí tránh được:** ~$0.01/giờ mỗi interface endpoint

### Bước 4: Xóa NAT Gateways

**4.1 Xóa NAT Gateway:**

1. Điều hướng đến **VPC > NAT Gateways**
2. Chọn NAT gateway được tạo trong workshop
3. **Actions** > **Delete NAT gateway**
4. Xác nhận xóa

**CLI Method:**
```bash
# Liệt kê NAT gateways
aws ec2 describe-nat-gateways --filter Name=vpc-id,Values=vpc-12345678

# Xóa NAT gateway
aws ec2 delete-nat-gateway --nat-gateway-id nat-12345678
```

**4.2 Giải phóng Elastic IP:**
NAT Gateway sử dụng Elastic IP, phải giải phóng sau khi xóa NAT Gateway:

1. Điều hướng đến **EC2 > Elastic IPs**
2. Chọn EIP được sử dụng bởi NAT Gateway
3. **Actions** > **Release Elastic IP address**

**CLI Method:**
```bash
# Liệt kê Elastic IPs
aws ec2 describe-addresses

# Giải phóng EIP
aws ec2 release-address --allocation-id eipalloc-12345678
```

**Phí tránh được:** ~$0.045/giờ + phí xử lý dữ liệu

### Bước 5: Xóa Security Groups

**5.1 Xóa Custom Security Groups:**

{{% notice info %}}
**Lưu ý**: Không thể xóa default security group. Chỉ xóa các security groups tùy chỉnh đã tạo.
{{% /notice %}}

1. Điều hướng đến **EC2 > Security Groups**
2. Chọn các security groups tùy chỉnh (không phải default)
3. **Actions** > **Delete security groups**

**CLI Method:**
```bash
# Liệt kê security groups không phải default
aws ec2 describe-security-groups --filters Name=vpc-id,Values=vpc-12345678 Name=group-name,Values=!default --query 'SecurityGroups[*].[GroupId,GroupName]'

# Xóa security group
aws ec2 delete-security-group --group-id sg-12345678
```

### Bước 6: Xóa các Tài nguyên CloudWatch

**6.1 Xóa CloudWatch Alarms:**

1. Điều hướng đến **CloudWatch > Alarms**
2. Chọn alarms liên quan đến workshop
3. **Actions** > **Delete**

**6.2 Xóa CloudWatch Dashboards:**

1. Điều hướng đến **CloudWatch > Dashboards**
2. Chọn dashboards đã tạo
3. **Delete dashboard**

**6.3 Xóa Log Groups:**

1. Điều hướng đến **CloudWatch > Log groups**
2. Chọn log groups liên quan (VPC Flow Logs, Lambda logs)
3. **Actions** > **Delete log group**

**CLI Method:**
```bash
# Xóa alarms
aws cloudwatch delete-alarms --alarm-names "HighBandwidthAlarm" "VPCFlowLogAlarm"

# Xóa log groups
aws logs delete-log-group --log-group-name /aws/vpc/flowlogs
aws logs delete-log-group --log-group-name /aws/lambda/my-function
```

**Phí tránh được:** ~$0.50/GB/tháng cho log storage

### Bước 7: Xóa Lambda Functions (nếu đã tạo)

**7.1 Xóa Lambda Functions:**

1. Điều hướng đến **Lambda > Functions**
2. Chọn functions đã tạo trong workshop
3. **Actions** > **Delete**
4. Xác nhận xóa

**CLI Method:**
```bash
# Liệt kê functions
aws lambda list-functions --query 'Functions[*].FunctionName'

# Xóa function
aws lambda delete-function --function-name bandwidth-auto-response
```

### Bước 8: Xóa Network ACLs (nếu đã sửa đổi)

**8.1 Reset Network ACLs:**
Nếu bạn đã sửa đổi network ACLs, reset về default:

1. Điều hướng đến **VPC > Network ACLs**
2. Chọn ACL đã sửa đổi
3. Xóa các rules tùy chỉnh
4. Chỉ giữ lại default rules

### Bước 9: Xóa Subnets

**9.1 Xóa tất cả Subnets:**

1. Điều hướng đến **VPC > Subnets**
2. Chọn tất cả subnets trong VPC workshop
3. **Actions** > **Delete subnet**
4. Xác nhận xóa

**CLI Method:**
```bash
# Liệt kê subnets trong VPC
aws ec2 describe-subnets --filters Name=vpc-id,Values=vpc-12345678

# Xóa subnet
aws ec2 delete-subnet --subnet-id subnet-12345678
```

### Bước 10: Xóa Route Tables

**10.1 Xóa Custom Route Tables:**

{{% notice info %}}
**Lưu ý**: Không thể xóa main route table. Chỉ xóa các route tables tùy chỉnh.
{{% /notice %}}

1. Điều hướng đến **VPC > Route Tables**
2. Chọn route tables tùy chỉnh (không phải main)
3. **Actions** > **Delete route table**

**CLI Method:**
```bash
# Liệt kê route tables không phải main
aws ec2 describe-route-tables --filters Name=vpc-id,Values=vpc-12345678 --query 'RouteTables[?Associations[0].Main!=`true`].[RouteTableId]'

# Xóa route table
aws ec2 delete-route-table --route-table-id rtb-12345678
```

### Bước 11: Xóa Internet Gateway

**11.1 Detach và Delete IGW:**

1. Điều hướng đến **VPC > Internet Gateways**
2. Chọn IGW attached đến workshop VPC
3. **Actions** > **Detach from VPC**
4. Sau khi detached, **Actions** > **Delete internet gateway**

**CLI Method:**
```bash
# Liệt kê IGWs
aws ec2 describe-internet-gateways --filters Name=attachment.vpc-id,Values=vpc-12345678

# Detach IGW
aws ec2 detach-internet-gateway --internet-gateway-id igw-12345678 --vpc-id vpc-12345678

# Xóa IGW
aws ec2 delete-internet-gateway --internet-gateway-id igw-12345678
```

### Bước 12: Xóa VPC

**12.1 Final VPC Deletion:**

Sau khi đã xóa tất cả tài nguyên phụ thuộc:

1. Điều hướng đến **VPC > Your VPCs**
2. Chọn workshop VPC
3. **Actions** > **Delete VPC**
4. Xác nhận xóa

**CLI Method:**
```bash
# Xóa VPC
aws ec2 delete-vpc --vpc-id vpc-12345678
```

---

## Xác minh Dọn dẹp Hoàn tất

### Kiểm tra Cuối cùng

1. **VPC Console**: Xác minh không còn workshop VPC
2. **EC2 Console**: Xác minh không còn instances, security groups
3. **CloudWatch**: Xác minh không còn alarms, dashboards
4. **Billing**: Kiểm tra charges dự kiến giảm

### Lệnh Xác minh CLI

```bash
# Kiểm tra không còn VPC
aws ec2 describe-vpcs --query 'Vpcs[?Tags[?Key==`Name` && contains(Value, `Workshop`)]]'

# Kiểm tra không còn running instances
aws ec2 describe-instances --filters Name=instance-state-name,Values=running --query 'Reservations[*].Instances[*].[InstanceId,Tags[?Key==`Name`].Value]'

# Kiểm tra CloudWatch alarms
aws cloudwatch describe-alarms --query 'MetricAlarms[?contains(AlarmName, `VPC`) || contains(AlarmName, `Bandwidth`)].AlarmName'
```

---

## Tóm tắt Chi phí Tránh được

Sau khi hoàn thành cleanup:

✅ **EC2 Instances**: $0.10-0.50/giờ tiết kiệm được  
✅ **NAT Gateway**: $0.045/giờ + data processing tiết kiệm được  
✅ **VPC Endpoints**: $0.01/giờ mỗi endpoint tiết kiệm được  
✅ **CloudWatch Logs**: $0.50/GB/tháng tiết kiệm được  
✅ **Elastic IPs**: $0.005/giờ tiết kiệm được  

**Tổng ước tính tiết kiệm**: $50-200/tháng tùy thuộc vào cấu hình

{{% notice tip %}}
**Mẹo**: Thiết lập billing alerts để theo dõi các charges không mong muốn trong tương lai!
{{% /notice %}}

---

Chúc mừng! Bạn đã hoàn thành việc dọn dẹp tài nguyên AWS Workshop một cách an toàn và tiết kiệm chi phí.

2. **Xóa các Log Groups tùy chỉnh**
   ```bash
   # Xóa log groups của VPC Flow Logs
   aws logs delete-log-group --log-group-name VPC-FlowLogs-Workshop
   ```

3. **Dọn dẹp Metric Filters**
   - Xóa tất cả metric filters tùy chỉnh đã tạo trong workshop

### Bước 3: Xóa VPC Endpoints

1. **Xóa Interface Endpoints**
   ```bash
   # Liệt kê các VPC endpoints
   aws ec2 describe-vpc-endpoints --filters "Name=vpc-id,Values=vpc-xxxxxxxxx"
   
   # Xóa từng endpoint
   aws ec2 delete-vpc-endpoint --vpc-endpoint-id vpce-xxxxxxxxx
   ```

2. **Xác nhận việc Xóa Endpoint**
   - Chờ tất cả endpoints được xóa hoàn toàn trước khi tiếp tục

### Bước 4: Kết thúc các Tài nguyên EC2

1. **Kết thúc các EC2 Instances**
   ```bash
   # Tìm các instances của workshop
   aws ec2 describe-instances --filters "Name=tag:Project,Values=Workshop-VPC" --query 'Reservations[].Instances[].InstanceId'
   
   # Kết thúc instances
   aws ec2 terminate-instances --instance-ids i-xxxxxxxxx i-yyyyyyyyy
   ```

2. **Chờ Instance Kết thúc**
   - Đảm bảo tất cả instances đã được kết thúc hoàn toàn trước khi tiếp tục

### Bước 5: Xóa Hạ tầng Mạng

1. **Xóa NAT Gateways**
   ```bash
   # Tìm NAT Gateways
   aws ec2 describe-nat-gateways --filter "Name=vpc-id,Values=vpc-xxxxxxxxx"
   
   # Xóa NAT Gateways
   aws ec2 delete-nat-gateway --nat-gateway-id nat-xxxxxxxxx
   ```

2. **Giải phóng Elastic IPs**
   ```bash
   # Tìm EIPs liên quan đến workshop
   aws ec2 describe-addresses --filters "Name=tag:Project,Values=Workshop-VPC"
   
   # Giải phóng EIPs
   aws ec2 release-address --allocation-id eipalloc-xxxxxxxxx
   ```

3. **Chờ NAT Gateway được Xóa**
   - NAT Gateways cần vài phút để xóa hoàn toàn

### Bước 6: Dọn dẹp các Thành phần VPC

1. **Xóa Subnets**
   ```bash
   # Liệt kê các subnets của workshop
   aws ec2 describe-subnets --filters "Name=vpc-id,Values=vpc-xxxxxxxxx"
   
   # Xóa từng subnet
   aws ec2 delete-subnet --subnet-id subnet-xxxxxxxxx
   ```

2. **Xóa Route Tables**
   ```bash
   # Tìm route tables tùy chỉnh (loại trừ main route table)
   aws ec2 describe-route-tables --filters "Name=vpc-id,Values=vpc-xxxxxxxxx"
   
   # Xóa route tables tùy chỉnh
   aws ec2 delete-route-table --route-table-id rtb-xxxxxxxxx
   ```

3. **Tách và Xóa Internet Gateway**
   ```bash
   # Tìm Internet Gateway
   aws ec2 describe-internet-gateways --filters "Name=attachment.vpc-id,Values=vpc-xxxxxxxxx"
   
   # Tách khỏi VPC
   aws ec2 detach-internet-gateway --internet-gateway-id igw-xxxxxxxxx --vpc-id vpc-xxxxxxxxx
   
   # Xóa Internet Gateway
   aws ec2 delete-internet-gateway --internet-gateway-id igw-xxxxxxxxx
   ```

### Bước 7: Xóa VPC

1. **Xóa Security Groups** (trừ default)
   ```bash
   # Tìm security groups tùy chỉnh
   aws ec2 describe-security-groups --filters "Name=vpc-id,Values=vpc-xxxxxxxxx"
   
   # Xóa security groups tùy chỉnh
   aws ec2 delete-security-group --group-id sg-xxxxxxxxx
   ```

2. **Xóa VPC**
   ```bash
   # Cuối cùng xóa VPC
   aws ec2 delete-vpc --vpc-id vpc-xxxxxxxxx
   ```

### Bước 8: Dọn dẹp Quản lý Chi phí

1. **Xóa AWS Budgets**
   - Điều hướng đến AWS Budgets Console
   - Xóa: `VPC-Infrastructure-Monthly`, các budget theo thành phần

2. **Xóa SNS Topics**
   ```bash
   # Xóa các SNS topics của workshop
   aws sns delete-topic --topic-arn arn:aws:sns:region:account:VPC-Security-Alerts
   aws sns delete-topic --topic-arn arn:aws:sns:region:account:cost-optimization
   ```

3. **Dọn dẹp Cost Allocation Tags**
   - Xóa các tags dành riêng cho workshop khỏi cài đặt cost allocation

---

### Xác minh Cuối cùng

### ✅ Danh sách Kiểm tra Dọn dẹp

- [ ] Tất cả hàm Lambda đã được xóa
- [ ] Tất cả quy tắc EventBridge đã được xóa  
- [ ] Tất cả cảnh báo CloudWatch đã được xóa
- [ ] Tất cả VPC endpoints đã được xóa
- [ ] Tất cả EC2 instances đã được kết thúc
- [ ] Tất cả NAT Gateways đã được xóa
- [ ] Tất cả Elastic IPs đã được giải phóng
- [ ] Tất cả subnets đã được xóa
- [ ] Tất cả route tables đã được xóa (trừ main)
- [ ] Internet Gateway đã được tách và xóa
- [ ] Tất cả security groups đã được xóa (trừ default)
- [ ] VPC đã được xóa
- [ ] Tất cả budgets đã được xóa
- [ ] Tất cả SNS topics đã được xóa

### Xác minh Không có Chi phí Phát sinh

1. **Kiểm tra AWS Billing Dashboard**
   - Xác minh không có chi phí phát sinh cho các tài nguyên đã xóa
   - Giám sát trong 24-48 giờ sau khi dọn dẹp

2. **Xem lại Cost Explorer**
   - Xác nhận xu hướng chi phí cho thấy tác động của việc xóa tài nguyên
   - Đảm bảo không có chi phí bất ngờ

{{% notice tip %}}
**Mẹo**: Thiết lập cảnh báo billing để thông báo nếu có chi phí bất ngờ phát sinh sau khi dọn dẹp.
{{% /notice %}}

---

### Tài liệu Tham khảo

- [Xóa VPC và các thành phần của nó](https://docs.aws.amazon.com/vpc/latest/userguide/working-with-vpcs.html#VPC_Deleting)
- [Quản lý chi phí AWS](https://docs.aws.amazon.com/awsaccountbilling/latest/aboutv2/)
- [AWS CLI Reference](https://docs.aws.amazon.com/cli/latest/reference/)

### Hoàn thành Dọn dẹp

Sau khi hoàn thành tất cả các bước trên, bạn đã dọn dẹp thành công tất cả tài nguyên được tạo trong workshop này. Hãy đảm bảo kiểm tra AWS Billing Dashboard trong vài ngày tới để xác nhận không có chi phí phát sinh bất ngờ.

**Chúc mừng bạn đã hoàn thành thành công AWS VPC Workshop!** 🎉
