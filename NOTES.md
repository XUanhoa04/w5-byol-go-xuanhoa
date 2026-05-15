# NOTES

### Strategy
**AWS Lambda Web Adapter (Strategy B)**

### Lý do chọn:
- **Thay đổi code = 0 dòng**: Giữ `server/server.go` và toàn bộ code Go hoàn toàn sạch, không cần import bất kỳ thư viện Lambda nào hay thay đổi logic app.
- **Cold start cực nhanh**: Ứng dụng Go kết hợp cùng Web Adapter mang lại cold start cực kì ấn tượng (thường dưới 300ms), tối ưu hơn rất nhiều so với Java Spring Boot hay Node.js.
- **Kiến trúc hiện đại**: Sử dụng Web Adapter (extension layer) là best practice hiện tại của AWS dành cho web framework trên Lambda (các proxy library cũ đã dần bị thay thế).

### Các bước đã thực hiện:
1. Tạo file `run.sh` ở root repo chứa startup script (`exec ./main`) và cấu hình các biến môi trường cần thiết.
2. Tạo `Makefile` định nghĩa rule `build-GinFunction` giúp compile Go code cho ARM64 Linux và copy script khởi chạy.
3. Chỉnh sửa `template.yaml`:
   - Chuyển `BuildMethod` sang `makefile`.
   - Cập nhật `Handler` thành `run.sh`.
   - Thêm Lambda Layer chính thức của AWS Lambda Web Adapter (`arn:aws:lambda:us-west-2:753240598075:layer:LambdaAdapterLayerArm64:27`).
   - Cấu hình environment variable `AWS_LAMBDA_EXEC_WRAPPER: /opt/bootstrap`.
4. Build và deploy bằng SAM. API Gateway URL tự động map path tới Gin router thông qua Web Adapter.

### Cold Start Đo Được
**Init Duration**: `103.32 ms`
Chạy Lệnh: `sam logs --stack-name byol-go-gin --region us-west-2 -t`
**Kết Quả**:
![](screenshots/cold-start.png)

**Cloudwatch Log**
![](screenshots/image.png)

---
**Link API Gateway URL**: `https://bmxdppk2wg.execute-api.us-west-2.amazonaws.com`  

**Test API Hello**: `https://bmxdppk2wg.execute-api.us-west-2.amazonaws.com/api/hello/TechX`
