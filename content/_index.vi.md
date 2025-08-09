---
title : "AWS VPC Workshop - Tối ưu hóa Network và Quản lý Chi phí"
date : 2024-01-01T10:00:00+07:00
weight : 0
chapter : false
---

# AWS VPC Workshop - Tối ưu hóa Network và Quản lý Chi phí

#### Tổng quan
Workshop này sẽ hướng dẫn bạn thiết lập và tối ưu hóa hạ tầng AWS Virtual Private Cloud (VPC) với trọng tâm vào hiệu suất mạng, giám sát và tối ưu hóa chi phí. Bạn sẽ học cách triển khai các thực tiễn tốt nhất cho thiết kế VPC, kích hoạt ghi nhật ký toàn diện, tối ưu hóa định tuyến, giám sát băng thông và mô hình hóa chi phí hiệu quả.

#### Những gì bạn sẽ học được
- **Thiết lập VPC**: Thiết kế và cấu hình kiến trúc VPC có thể mở rộng
- **Nhật ký Luồng**: Triển khai giám sát lưu lượng mạng toàn diện
- **Tối ưu Định tuyến**: Cấu hình chiến lược định tuyến hiệu quả
- **Giám sát Băng thông**: Thiết lập theo dõi hiệu suất mạng thời gian thực
- **Mô hình Chi phí**: Triển khai chiến lược tối ưu hóa chi phí
- **Thực tiễn Tốt nhất**: Học các phương pháp tiêu chuẩn của ngành

#### Điều kiện tiên quyết
- Hiểu biết cơ bản về các khái niệm networking AWS
- Tài khoản AWS với quyền quản trị
- Quen thuộc với việc điều hướng AWS console

#### Kiến trúc Workshop
Workshop này minh họa thiết lập VPC sẵn sàng cho production với:
- Triển khai Multi-AZ cho tính sẵn sàng cao
- Cấu hình các mạng con công cộng và riêng tư
- Thiết lập Cổng Internet và Cổng NAT
- Triển khai Nhóm Bảo mật và Danh sách Kiểm soát Truy cập Mạng
- VPC Flow Logs cho giám sát mạng
- Chiến lược tối ưu hóa chi phí

![VPC Architecture](/images/vpc-workshop-architecture.png?featherlight=false&width=90pc)

{{% notice info%}}
**Thời gian ước tính**: 2-3 giờ  
**Chi phí**: Workshop này sẽ phát sinh chi phí AWS tối thiểu (thường là $1-5) cho các tài nguyên được sử dụng trong các bài tập.
{{% /notice%}}

#### Các Module Workshop

1. [Thiết lập và Cấu hình VPC](1-vpc-setup/)
2. [Triển khai Nhật ký Luồng VPC](2-flow-logs/)
3. [Chiến lược Tối ưu hóa Định tuyến](3-routing-optimization/)
4. [Thiết lập Giám sát Băng thông](4-bandwidth-monitoring/)
5. [Mô hình hóa và Tối ưu hóa Chi phí](5-cost-modeling/)
6. [Tóm tắt Workshop](6-summary/)
7. [Dọn dẹp Tài nguyên](7-clean-up/)
