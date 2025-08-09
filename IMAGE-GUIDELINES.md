# 📸 Hướng dẫn sử dụng Screenshots trong Workshop

## 🎯 Mục đích
Tài liệu này hướng dẫn cách thêm screenshots vào workshop content để tạo trải nghiệm học tập tốt nhất.

## 📁 Cấu trúc thư mục Images

```
static/
└── images/
    ├── 1-vpc-setup/
    │   ├── step-01-vpc-console.png
    │   ├── step-02-create-vpc-options.png
    │   ├── step-03-vpc-basic-config.png
    │   ├── step-04-subnet-configuration.png
    │   ├── step-05-advanced-subnet-settings.png
    │   ├── step-06-review-configuration.png
    │   ├── step-07-creation-in-progress.png
    │   ├── result-01-vpc-dashboard.png
    │   ├── result-02-route-tables.png
    │   └── result-03-subnets-overview.png
    ├── 2-flow-logs/
    │   ├── step-01-cloudwatch-console.png
    │   ├── step-02-create-log-group.png
    │   ├── step-03-vpc-flow-logs-config.png
    │   ├── step-04-metric-filters.png
    │   ├── result-01-flow-logs-data.png
    │   └── dashboard-01-network-monitoring.png
    ├── 3-routing-optimization/
    │   ├── step-01-vpc-endpoints-console.png
    │   ├── step-02-s3-gateway-endpoint.png
    │   ├── step-03-interface-endpoints.png
    │   ├── result-01-cost-comparison.png
    │   └── dashboard-01-routing-optimization.png
    ├── 4-bandwidth-monitoring/
    │   ├── step-01-cloudwatch-agent.png
    │   ├── step-02-custom-metrics.png
    │   ├── dashboard-01-bandwidth-performance.png
    │   └── result-01-performance-improvements.png
    ├── 5-cost-modeling/
    │   ├── step-01-cost-explorer.png
    │   ├── step-02-aws-budgets.png
    │   ├── step-03-cost-automation.png
    │   ├── dashboard-01-cost-analysis.png
    │   └── result-01-cost-savings.png
    └── 6-summary/
        ├── completion-certificate.png
        ├── architecture-overview.png
        └── cleanup-verification.png
```

## 🎨 Quy tắc đặt tên file

### Tiền tố (Prefix)
- `step-XX-` : Screenshots của từng bước thực hiện
- `result-XX-` : Screenshots kết quả sau khi hoàn thành
- `dashboard-XX-` : Screenshots của dashboards/monitoring
- `troubleshooting-XX-` : Screenshots cho troubleshooting
- `architecture-XX-` : Diagrams kiến trúc

### Tên file (Descriptive)
- Sử dụng lowercase và dấu gạch ngang (-)
- Mô tả ngắn gọn nội dung ảnh
- Ví dụ: `step-01-vpc-console.png`

### Định dạng file
- **PNG**: Khuyên dùng cho screenshots (lossless compression)
- **JPG**: Cho photos/images với nhiều màu sắc
- **SVG**: Cho diagrams/icons vector

## 📝 Cách sử dụng trong Markdown

### 1. Cú pháp cơ bản
```markdown
![Alt Text](/images/module-name/filename.png)
```

### 2. Với Hugo shortcode cho responsive images
```markdown
![Alt Text](/images/module-name/filename.png?featherlight=false&width=90pc)
```

### 3. Với caption và lightbox
```markdown
{{< figure src="/images/1-vpc-setup/step-01-vpc-console.png" 
           title="VPC Console Homepage" 
           alt="AWS VPC Console main dashboard" 
           width="90%" >}}
```

### 4. Images với click-to-zoom
```markdown
![VPC Dashboard](/images/1-vpc-setup/result-01-vpc-dashboard.png?featherlight=true&width=90pc)
```

## 🔧 Parameters cho images

- `width=90pc` : Độ rộng 90% của container
- `height=500px` : Chiều cao cố định
- `featherlight=true` : Enable click-to-zoom
- `featherlight=false` : Disable click-to-zoom

## 📐 Best Practices cho Screenshots

### 1. Chất lượng ảnh
- **Resolution**: Minimum 1920x1080 cho desktop screenshots
- **DPI**: 96 DPI để web display
- **Compression**: PNG cho UI screenshots, JPG cho photos

### 2. Crop và Framing
- Crop để focus vào phần quan trọng
- Include đủ context để người đọc hiểu
- Consistent browser/window chrome

### 3. Annotations
- Use arrows, boxes để highlight important areas
- Consistent color scheme (red cho important, blue cho info)
- Font size đủ lớn để đọc được

### 4. File Size Optimization
```bash
# Optimize PNG files
pngquant --quality=65-80 input.png --output optimized.png

# Optimize JPG files
jpegoptim --max=85 --strip-all image.jpg
```

## 🎯 Screenshots cần thiết cho mỗi Module

### Module 1: VPC Setup
- [ ] VPC Console homepage
- [ ] Create VPC wizard - step 1
- [ ] VPC basic configuration
- [ ] Subnet configuration screen
- [ ] Advanced settings
- [ ] Review page
- [ ] Creation in progress
- [ ] Completed VPC dashboard
- [ ] Route tables view
- [ ] Subnets overview

### Module 2: Flow Logs
- [ ] CloudWatch Console
- [ ] Create Log Group
- [ ] VPC Flow Logs configuration
- [ ] Log Group với data
- [ ] Metric filters setup
- [ ] CloudWatch Insights query
- [ ] Custom dashboard

### Module 3: Routing Optimization
- [ ] VPC Endpoints console
- [ ] S3 Gateway Endpoint creation
- [ ] Interface Endpoint configuration
- [ ] Route table changes
- [ ] Cost comparison before/after

### Module 4: Bandwidth Monitoring
- [ ] CloudWatch Agent installation
- [ ] Custom metrics configuration
- [ ] Performance dashboard
- [ ] Bandwidth utilization charts

### Module 5: Cost Modeling
- [ ] AWS Cost Explorer
- [ ] Budget creation
- [ ] Cost allocation tags
- [ ] Forecasting dashboard
- [ ] Optimization recommendations

### Module 6: Summary
- [ ] Architecture overview diagram
- [ ] Completion certificate
- [ ] Cleanup verification
- [ ] Final cost analysis

## 🔄 Workflow cho việc thêm Screenshots

### Bước 1: Preparation
1. Setup consistent browser window size (1920x1080)
2. Use incognito/private mode để clean UI
3. Prepare demo data/accounts

### Bước 2: Capture
1. Follow workshop steps exactly
2. Take screenshots at each major step
3. Capture both process và results

### Bước 3: Processing
1. Crop screenshots appropriately
2. Add annotations if needed
3. Optimize file sizes
4. Rename according to convention

### Bước 4: Integration
1. Copy files to appropriate directories
2. Update markdown content
3. Test image display
4. Verify responsive behavior

## 🛠️ Tools khuyên dùng

### Screenshot Tools
- **Windows**: Snipping Tool, Lightshot, Greenshot
- **Mac**: Screenshot utility (Cmd+Shift+4), CleanShot X
- **Cross-platform**: Flameshot, ShareX

### Image Editing
- **Basic**: Paint.NET, GIMP
- **Professional**: Photoshop, Figma
- **Online**: Canva, Photopea

### Optimization Tools
- **TinyPNG**: Online PNG/JPG compression
- **ImageOptim** (Mac): Lossless compression
- **OptiPNG/PNGCrush**: Command line tools

## 📊 Image Analytics

Track image performance:
- Load times
- User engagement
- Most viewed screenshots
- Error rates

## ❓ Troubleshooting

### Images không hiển thị
- Check file path (case sensitive)
- Verify file exists in static/images/
- Check markdown syntax
- Clear browser cache

### Images quá lớn
- Optimize file size
- Use appropriate compression
- Consider lazy loading

### Responsive issues
- Test on different screen sizes
- Use percentage-based widths
- Implement proper CSS media queries

---

*Tài liệu này sẽ được cập nhật thường xuyên khi có thêm best practices mới.*
