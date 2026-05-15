# BYOL Challenge - Go + Gin

### 1. Strategy đã chọn
Mình dùng **AWS Lambda Web Adapter (Strategy B)**.

### 2. Lý do chọn
- **Zero code changes:** Đây là lý do chính. Mình không phải sửa bất kỳ dòng code nào trong file `server.go` hay `main.go` cả. Không cần cài thêm thư viện proxy hay viết lại router.
- **Tốc độ:** Go vốn dĩ đã có cold start cực nhanh, kết hợp với Web Adapter thì Init Duration rất thấp (kết quả đo được ở dưới).
- **Best practice:** Dùng Web Adapter (Lambda layer) đang là xu hướng chuẩn hiện nay của AWS để chạy các ứng dụng web thông thường lên Serverless thay vì dùng các thư viện wrapper cũ.

### 3. Cách mình setup
- Tạo file `run.sh` để gọi lệnh `exec ./main`.
- Thêm `Makefile` để build Go code cho bản Linux ARM64 và copy chung với file script `run.sh`.
- Update lại `template.yaml`: 
  - Chuyển sang build bằng `makefile`.
  - Trỏ `Handler` về file `run.sh`.
  - Thêm layer của Lambda Web Adapter (`arn:aws:lambda:us-west-2:753240598075:layer:LambdaAdapterLayerArm64:27`).
  - Set thêm environment variable `AWS_LAMBDA_EXEC_WRAPPER: /opt/bootstrap`.
- Cuối cùng là gõ `sam build --use-container` và `sam deploy`.

### 4. Kết quả đo Cold Start
Mình chạy lệnh `sam logs --stack-name byol-go-gin --region us-west-2 -t` để check lúc mới deploy xong:
- **Init Duration**: `103.32 ms`

**Log từ Terminal:**
![](screenshots/cold-start.png)

**Log trên Cloudwatch:**
![](screenshots/image.png)

---
### 5. Link Test Thực Tế
- **Trang chủ:** `https://bmxdppk2wg.execute-api.us-west-2.amazonaws.com`
- **Test API Hello:** `https://bmxdppk2wg.execute-api.us-west-2.amazonaws.com/api/hello/TechX`
