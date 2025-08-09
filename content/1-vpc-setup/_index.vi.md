---
title : "Thiết lập và Cấu hình VPC"
date : 2024-01-01T10:00:00+07:00
weight : 1
chapter : false
pre : " <b> 1. </b> "
---

## Thiết lập và Cấu hình VPC

Trong module này, bạn sẽ tạo hạ tầng VPC nền tảng để phục vụ như là xương sống cho các tài nguyên AWS của bạn. Bao gồm thiết lập các mạng con, cổng internet, và bảng định tuyến theo các thực tiễn tốt nhất của AWS.

### Mục tiêu học tập
Khi kết thúc module này, bạn sẽ có thể:
- Thiết kế kiến trúc VPC có khả năng mở rộng
- Tạo các mạng con công cộng và riêng tư trên nhiều Vùng Sẵn sàng
- Cấu hình Cổng Internet và Cổng NAT cho kết nối internet
- Thiết lập bảng định tuyến và nhóm bảo mật phù hợp
- Hiểu các khái niệm cơ bản về VPC networking

### Tổng quan Kiến trúc
Chúng ta sẽ tạo một VPC sẵn sàng cho production với các thành phần sau:

**Các thành phần chúng ta sẽ tạo:**
- **VPC**: Mạng ảo được dành riêng cho tài khoản AWS của bạn
- **Mạng Con Công cộng**: Cho các tài nguyên cần truy cập internet trực tiếp
- **Mạng Con Riêng tư**: Cho các tài nguyên backend cần bảo mật bổ sung
- **Cổng Internet**: Cho phép giao tiếp giữa VPC và internet
- **Cổng NAT**: Cho phép các tài nguyên trong mạng con riêng tư truy cập internet
- **Bảng Định tuyến**: Kiểm soát định tuyến lưu lượng trong VPC
- **Nhóm Bảo mật**: Tường lửa ảo cho các phiên bản EC2

### Điều kiện tiên quyết
- Tài khoản AWS với quyền quản trị
- Hiểu biết cơ bản về địa chỉ IP và ký hiệu CIDR
- Quen thuộc với việc điều hướng AWS Console

### Thời gian hoàn thành
**Thời gian ước tính:** 30-45 phút

---

### Bước 1: Tạo VPC

1. **Mở VPC Console**
   - Điều hướng đến [VPC Console](https://console.aws.amazon.com/vpc/)
   - Đảm bảo bạn đang ở khu vực AWS mong muốn
   - Click **"Create VPC"**

2. **Cấu hình VPC**
   - Chọn **"VPC only"** để có control hoàn toàn về configuration
   - **Name tag**: `Workshop-VPC`
   - **IPv4 CIDR block**: `10.0.0.0/16`
   - **IPv6 CIDR block**: No IPv6 CIDR block
   - **Tenancy**: Default
   - Click **"Create VPC"**

{{% notice info %}}
CIDR block `10.0.0.0/16` cung cấp 65,536 địa chỉ IP, phù hợp cho hầu hết các workshops và triển khai nhỏ đến trung bình.
{{% /notice %}}

### Bước 2: Tạo Mạng Con

Chúng ta sẽ tạo 4 mạng con trên 2 Vùng Sẵn sàng:

**Mạng Con Công cộng:**
- **Mạng Con Công cộng 1**: `10.0.1.0/24` trong AZ-a
- **Mạng Con Công cộng 2**: `10.0.2.0/24` trong AZ-b

**Mạng Con Riêng tư:**
- **Mạng Con Riêng tư 1**: `10.0.11.0/24` trong AZ-a  
- **Mạng Con Riêng tư 2**: `10.0.12.0/24` trong AZ-b

1. **Tạo Mạng Con Công cộng 1:**
   - Trong VPC Console, chọn **"Subnets"** từ sidebar
   - Click **"Create subnet"**
   - Chọn VPC `Workshop-VPC` vừa tạo
   - **Subnet name**: `Public-Subnet-1`
   - **Availability Zone**: Chọn AZ đầu tiên (vd: us-east-1a)
   - **IPv4 CIDR block**: `10.0.1.0/24`
   - Click **"Create subnet"**

2. **Lặp lại cho các subnets còn lại:**
   - Tạo Public Subnet 2: `10.0.2.0/24` trong AZ khác
   - Tạo Private Subnet 1: `10.0.11.0/24` trong AZ đầu tiên  
   - Tạo Private Subnet 2: `10.0.12.0/24` trong AZ thứ hai

### Bước 3: Tạo và Cấu hình Internet Gateway

1. **Tạo Internet Gateway:**
   - Trong VPC Console, chọn **"Internet Gateways"** từ sidebar
   - Click **"Create internet gateway"**
   - **Name tag**: `Workshop-IGW`
   - Click **"Create internet gateway"**

2. **Attach Internet Gateway vào VPC:**
   - Sau khi tạo xong, click **"Actions"** → **"Attach to VPC"**
   - Chọn VPC `Workshop-VPC`
   - Click **"Attach internet gateway"**

### Bước 4: Tạo Route Tables

1. **Tạo Public Route Table:**
   - Trong VPC Console, chọn **"Route Tables"** từ sidebar
   - Click **"Create route table"**
   - **Name tag**: `Public-RT`
   - **VPC**: Chọn `Workshop-VPC`
   - Click **"Create route table"**

2. **Tạo Private Route Table:**
   - **Name tag**: `Private-RT`
   - **VPC**: `Workshop-VPC`

### Bước 5: Cấu hình Routes

1. **Cấu hình Public Route Table:**
   - Chọn `Public-RT` route table
   - Click tab **"Routes"** → **"Edit routes"**
   - Click **"Add route"**
   - **Destination**: `0.0.0.0/0`
   - **Target**: Internet Gateway → chọn `Workshop-IGW`
   - Click **"Save changes"**

### Bước 6: Associate Subnets với Route Tables

1. **Gán Public Subnets:**
   - Chọn `Public-RT`
   - Click tab **"Subnet associations"** → **"Edit subnet associations"**
   - Check các public subnets (10.0.1.0/24 và 10.0.2.0/24)
   - Click **"Save associations"**

2. **Gán Private Subnets:**
   - Chọn `Private-RT`
   - Click tab **"Subnet associations"** → **"Edit subnet associations"**
   - Check các private subnets (10.0.11.0/24 và 10.0.12.0/24)
   - Click **"Save associations"**

### Bước 7: Tạo NAT Gateway (Optional)

Để cho phép private subnets truy cập internet:

1. **Tạo NAT Gateway:**
   - Trong VPC Console, chọn **"NAT Gateways"**
   - Click **"Create NAT Gateway"**
   - **Name**: `Workshop-NAT`
   - **Subnet**: Chọn một public subnet
   - **Connectivity type**: Public
   - **Elastic IP allocation**: Click **"Allocate Elastic IP"**
   - Click **"Create NAT Gateway"**

2. **Cập nhật Private Route Table:**
   - Chọn `Private-RT`
   - Click **"Edit routes"** → **"Add route"**
   - **Destination**: `0.0.0.0/0`
   - **Target**: NAT Gateway → chọn `Workshop-NAT`
   - Click **"Save changes"**

### Bước 8: Xác minh Thiết lập

Kiểm tra các thành phần đã được tạo:

1. **VPC Components:**
   - ✅ 1 VPC với CIDR `10.0.0.0/16`
   - ✅ 1 Internet Gateway đã attach vào VPC
   - ✅ 4 Subnets (2 public, 2 private) 
   - ✅ 2 Route Tables (Public-RT, Private-RT)
   - ✅ 1 NAT Gateway (optional)

2. **Route Configurations:**
   - Public Route Table có route `0.0.0.0/0` → Internet Gateway
   - Private Route Table có route `0.0.0.0/0` → NAT Gateway (nếu có)
   - Subnets được associate với đúng route tables

{{% notice tip %}}
Sử dụng VPC Wizard để tạo nhanh, hoặc thiết lập thủ công để hiểu rõ từng component.
{{% /notice %}}

{{% notice warning %}}
**Chi phí:** NAT Gateway tính phí theo giờ và data transfer. Trong lab environment, có thể skip bước này.
{{% /notice %}}

---

### 📋 Checkpoint

✅ Tạo VPC với CIDR `10.0.0.0/16`  
✅ Thiết lập 4 subnets trên 2 AZ  
✅ Tạo và attach Internet Gateway  
✅ Cấu hình Route Tables  
✅ Associate subnets với route tables  
✅ (Optional) Tạo NAT Gateway

### Troubleshooting

**Lỗi thường gặp:**
- **Subnet không thể access internet:** Kiểm tra route table và IGW attachment
- **CIDR overlap:** Đảm bảo các subnet CIDR không trùng lặp
- **AZ unavailable:** Chọn AZ khác nếu cần

### Architecture hoàn thành

```
Workshop-VPC (10.0.0.0/16)
├── Public Subnet 1 (10.0.1.0/24) - AZ-a
├── Public Subnet 2 (10.0.2.0/24) - AZ-b  
├── Private Subnet 1 (10.0.11.0/24) - AZ-a
├── Private Subnet 2 (10.0.12.0/24) - AZ-b
├── Internet Gateway (Workshop-IGW)
├── NAT Gateway (Workshop-NAT) - Optional
├── Public Route Table → Internet Gateway
└── Private Route Table → NAT Gateway
```

### Bước tiếp theo

Chuyển sang [Module 2: VPC Flow Logs](../2-flow-logs/) để triển khai monitoring và logging.

---

### Tài liệu tham khảo

- [AWS VPC User Guide](https://docs.aws.amazon.com/vpc/latest/userguide/)
- [VPC Best Practices](https://docs.aws.amazon.com/vpc/latest/userguide/vpc-security-best-practices.html)
- [CIDR Planning Guide](https://docs.aws.amazon.com/vpc/latest/userguide/VPC_Subnets.html)
