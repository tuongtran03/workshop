# Script to rename files without spaces
cd "C:\Users\Tuong\Desktop\Workshop-template\static\images\1-vpc-setup"

# Rename files to remove spaces
Move-Item "attach vao VPC.png" "attach-vao-VPC.png"
Move-Item "attach vao VPC1.png" "attach-vao-VPC1.png"  
Move-Item "attach vao VPC2.png" "attach-vao-VPC2.png"
Move-Item "cau hinh ruote cho public.png" "cau-hinh-route-cho-public.png"
Move-Item "cau hinh ruote cho public2.png" "cau-hinh-route-cho-public2.png"
Move-Item "cau hinh ruote cho public3.png" "cau-hinh-route-cho-public3.png"
Move-Item "gan subnet cho rt1.png" "gan-subnet-cho-rt1.png"
Move-Item "gan subnet cho rt2.png" "gan-subnet-cho-rt2.png"
Move-Item "gan subnet cho rt3.png" "gan-subnet-cho-rt3.png"
Move-Item "gan subnet cho rt4.png" "gan-subnet-cho-rt4.png"
Move-Item "gan subnet cho rt5.png" "gan-subnet-cho-rt5.png"
Move-Item "gan subnet cho rt6.png" "gan-subnet-cho-rt6.png"
Move-Item "tao igw.png" "tao-igw.png"
Move-Item "tao rt1.png" "tao-rt1.png"
Move-Item "tao rt2.png" "tao-rt2.png"
Move-Item "tao rt3.png" "tao-rt3.png"
Move-Item "tao subnet1.png" "tao-subnet1.png"
Move-Item "tao subnet2.png" "tao-subnet2.png"

Write-Host "✅ All files renamed successfully!" -ForegroundColor Green
dir
