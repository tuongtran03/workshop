# 🔧 Sửa lỗi Images và Port Hugo Server

## ❌ Vấn đề gặp phải:

1. **Hình ảnh không hiển thị**: Do tên file có khoảng trắng và ký tự đặc biệt
2. **Port thay đổi từ 1313 → 57300**: Hugo tự động chọn port khác khi 1313 bị occupied

## ✅ Giải pháp đã thực hiện:

### 1. Sửa đường dẫn hình ảnh

**Đã encode URL cho các file có khoảng trắng:**

- `tao subnet1.png` → `tao%20subnet1.png`
- `tao subnet2.png` → `tao%20subnet2.png`  
- `tao igw.png` → `tao%20igw.png`
- `attach vao VPC.png` → `attach%20vao%20VPC.png`
- `cau hinh ruote cho public.png` → `cau%20hinh%20ruote%20cho%20public.png`
- `gan subnet cho rt1.png` → `gan%20subnet%20cho%20rt1.png`

**Tất cả các file đã được cập nhật trong `content/1-vpc-setup/_index.vi.md`**

### 2. Sửa Port Hugo Server

#### Cách 1: Dừng server hiện tại và restart
```powershell
# Bước 1: Dừng server hiện tại (Ctrl+C trong terminal đang chạy hugo)
# Bước 2: Chạy với port cố định
cd "C:\Users\Tuong\Desktop\Workshop-template"
hugo server --port 1313
```

#### Cách 2: Nếu port 1313 bị occupied
```powershell
# Kiểm tra process nào đang sử dụng port 1313
netstat -ano | findstr :1313

# Kill process nếu cần (thay PID bằng số thực tế)
taskkill /PID <PID> /F

# Sau đó chạy lại
hugo server --port 1313
```

#### Cách 3: Sử dụng port khác nhưng update links
```powershell
# Nếu muốn dùng port khác (ví dụ 3000)
hugo server --port 3000
# Thì truy cập: http://localhost:3000
```

## 🎯 Hướng dẫn thực hiện:

### Bước 1: Kiểm tra hình ảnh
1. Mở browser và đi tới workshop
2. Scroll xuống Module 1 để check images
3. Nếu vẫn không hiển thị, check Console (F12) xem lỗi gì

### Bước 2: Restart Hugo Server
```powershell
# Trong PowerShell:
cd "C:\Users\Tuong\Desktop\Workshop-template"

# Dừng server cũ nếu đang chạy (Ctrl+C)
# Chạy lại với port 1313
hugo server --port 1313 --bind 127.0.0.1

# Hoặc nếu muốn accessible từ network khác:
hugo server --port 1313 --bind 0.0.0.0
```

### Bước 3: Verify kết quả
- Mở browser: `http://localhost:1313`
- Check tất cả images trong Module 1 hiển thị đúng
- Test navigation giữa các modules

## 🐛 Troubleshooting bổ sung:

### Nếu images vẫn không hiển thị:

1. **Check file paths**:
   ```powershell
   dir "C:\Users\Tuong\Desktop\Workshop-template\static\images\1-vpc-setup\"
   ```

2. **Clear browser cache**:
   - Ctrl+Shift+R (hard refresh)
   - Hoặc F12 → Network tab → check "Disable cache"

3. **Check Hugo config**:
   - Verify `static` directory structure
   - Ensure no typo trong đường dẫn

### Nếu port 1313 vẫn không work:

1. **Find available ports**:
   ```powershell
   netstat -an | findstr LISTENING
   ```

2. **Use alternative port**:
   ```powershell
   hugo server --port 8080
   # Access: http://localhost:8080
   ```

## ✨ Best Practices:

1. **Tên file images**: Không dùng khoảng trắng, ký tự đặc biệt
2. **Consistent naming**: `step-01-create-vpc.png`, `result-01-dashboard.png`  
3. **Port management**: Always specify port explicitly
4. **Browser testing**: Test với multiple browsers

## 📁 Current Image Structure:

```
static/images/1-vpc-setup/
├── attach%20vao%20VPC.png ✅
├── attach%20vao%20VPC1.png ✅  
├── attach%20vao%20VPC2.png ✅
├── cau%20hinh%20ruote%20cho%20public.png ✅
├── cau%20hinh%20ruote%20cho%20public2.png ✅
├── cau%20hinh%20ruote%20cho%20public3.png ✅
├── gan%20subnet%20cho%20rt1.png ✅
├── gan%20subnet%20cho%20rt2.png ✅
├── gan%20subnet%20cho%20rt3.png ✅
├── gan%20subnet%20cho%20rt4.png ✅
├── gan%20subnet%20cho%20rt5.png ✅
├── gan%20subnet%20cho%20rt6.png ✅
├── tao%20igw.png ✅
├── tao%20rt1.png ✅
├── tao%20rt2.png ✅
├── tao%20rt3.png ✅
├── tao%20subnet1.png ✅
└── tao%20subnet2.png ✅
```

---

**Status**: ✅ Đã sửa tất cả đường dẫn images trong Module 1
**Next**: Restart Hugo server với port 1313 và test images
