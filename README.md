# DiceScan iOS — quét bàn Sic Bo ngay trên màn hình điện thoại

App iOS (SwiftUI + ReplayKit Broadcast Extension) tự đọc bảng kết quả (3 con xúc xắc + Tài/Xỉu)
đang hiện **trên màn hình máy** trong lúc bạn xem live ok365, rồi hiện kết quả lên màn hình.

Cách hoạt động:

1. Bạn bấm bắt đầu quay màn hình (Broadcast) trong app.
2. Extension (ReplayKit) nhận frame màn hình ở tốc độ ~3 lần/giây, thu về kích thước 480px, chạy
   thuật toán nhận 3 ô xúc xắc + đếm chấm (cùng thuật toán với bản `Dice_Scanner` trước đây),
   chốt kết quả Tài / Xỉu / Bộ ba.
3. Kết quả đẩy qua HTTP nội bộ `127.0.0.1:8765` cho app, và gửi 1 thông báo (banner) để hiện
   đè lên màn hình khi bạn đang ở Safari.
4. App có sẵn 3 tab: **Quét** (nút bắt đầu + kết quả to), **Lịch sử**, **Xem live**
   (trình duyệt nhúng + thanh kết quả nổi ở trên) — vào live ngay trong app thì kết quả hiện liền.

---

## ⚠️ Vì sao gói này chưa có file .ipa

Máy dựng bản này chạy Linux, không có macOS/Xcode nên **không biên dịch ra IPA tại đây được**.
Có 2 đường lấy IPA, đều miễn phí:

### Cách A — GitHub Actions (không cần Mac)

1. Tạo 1 repo **public** trên GitHub, up toàn bộ nội dung thư mục này lên (kể cả thư mục ẩn
   `.github/workflows/build-ipa.yml`).
2. Vào tab **Actions** → chọn **Build unsigned IPA** → bấm **Run workflow**.
3. Chờ ~5–8 phút → mở run vừa chạy → tải artifact **DiceScan-unsigned-ipa** → được
   `DiceScan-unsigned.ipa`.
4. Ký + cài bằng Sideloadly / AltStore (xem dưới).

### Cách B — có Mac

```bash
brew install xcodegen
cd DiceScanApp
xcodegen generate
open DiceScan.xcodeproj
```

Trong Xcode: chọn team Apple ID của bạn cho **cả 2 target** (DiceScan + DiceScanBroadcast),
cắm iPhone vào, Run. (Cần cài app 1 lần từ Xcode để ủy quyền; sau đó máy tự tin tưởng cert.)

---

## Ký và cài lên iPhone

### Windows (Sideloadly — dễ nhất)

1. Tải Sideloadly (sideloadly.io) và cài iTunes từ web Apple (dùng cho driver).
2. Cắm iPhone, mở Sideloadly, kéo file `DiceScan-unsigned.ipa` vào.
3. Điền Apple ID của bạn → **Start**. Nhập mật khẩu Apple ID khi được hỏi (2FA nếu có).
4. Trên iPhone: **Cài đặt → Cài đặt chung → VPN & Quản lý thiết bị → tin cậy chứng chỉ
   developer**. Nếu bị báo "không xác minh được ứng dụng" thì bật **Chế độ nhà phát triển**:
   Cài đặt → Quyền riêng tư & Bảo mật → Chế độ nhà phát triển (iOS 16+).

### AltStore (tự ký lại, không cần PC sau lần đầu)

Cài AltStore trên máy tính (Windows/Mac) → cài AltStore lên iPhone → trong AltStore mở file IPA
→ nhập Apple ID.

### TrollStore

Nếu iOS của bạn nằm trong dải TrollStore hỗ trợ (iOS 14.0–16.6.1, 17.0) thì cài trực tiếp IPA,
không hết hạn 7 ngày.

> Apple ID miễn phí: app hết hạn sau **7 ngày**, phải ký lại (Sideloadly/AltStore làm lại).
> Apple Developer Program 99$/năm thì 1 năm.
> App dùng extension ReplayKit nên **phải cài qua máy tính/AltStore**, không cài kiểu
> "web clip" được.

---

## Cách dùng sau khi cài

1. Mở **DiceScan** → bấm nút tròn giữa trang → chọn **DiceScan Broadcast** → **Bắt đầu phát**.
   (Lần đầu iOS sẽ hỏi quyền thông báo: bấm **Cho phép** để có banner kết quả.)
2. Chuyển sang tab **Xem live**, dán link live ok365 vào ô trên cùng, bấm **Mở**.
   Hoặc bấm Home rồi mở Safari như bình thường — app vẫn quét nền.
3. Mỗi ván khi bàn hiện 3 con xúc xắc + Tài/Xỉu, app tự đọc trong ~0.5s:
   - Banner thông báo hiện trên đầu màn hình (khi đang ở app khác / Safari).
   - Trong tab **Xem live** có thanh kết quả nổi phía trên.
   - Tab **Lịch sử** lưu toàn bộ ván (giờ, 3 con, tổng, Tài/Xỉu, số ván/Tài/Xỉu/Bộ ba).
4. Dừng: mở **Trung tâm điều khiển** → bấm nút ghi màn hình đang đỏ → **Dừng**.

---

## Giới hạn đã biết

- **iOS không cho app khác vẽ đè lên màn hình.** Cách hiển thị khi đang ở Safari là **banner
  thông báo** (app gửi local notification). Muốn có bảng kết quả to, dùng tab **Xem live** trong app.
- Chỉ đọc được đúng bảng kết quả **3 ô xúc xắc trắng nằm cùng hàng** như trong video mẫu.
  Không đọc lịch sử dạng `136 345 556…`, không đọc lúc xúc xắc còn trong hộp.
- Thuật toán chạy ~3 frame/giây, kết quả trả trong vòng ~0.5 giây sau khi bàn hiện kết quả.
- Mình không có máy Mac/iPhone ở đây nên **chưa build/chạy thử trên máy thật**. Code đã soát
  tay; nếu build báo lỗi thì gửi log, mình sửa.

## Cấu trúc

```
DiceScanApp/
├── project.yml               # XcodeGen: 2 target + scheme
├── DiceScan/                 # app chính (SwiftUI)
│   ├── DiceScanApp.swift
│   ├── ContentView.swift     # 3 tab
│   ├── ScanView.swift        # nút bắt đầu + kết quả to + thống kê
│   ├── HistoryView.swift     # lịch sử
│   ├── BrowserView.swift     # WKWebView + thanh kết quả nổi
│   ├── BroadcastPickerView.swift
│   ├── DiceFaceView.swift
│   ├── ResultClient.swift    # poll http://127.0.0.1:8765/state
│   └── Info.plist
├── DiceScanBroadcast/        # extension quay màn hình
│   ├── SampleHandler.swift   # RPBroadcastSampleHandler
│   ├── FrameScanner.swift    # CVPixelBuffer → ảnh xám 480px
│   ├── SessionStore.swift    # chống trùng, lưu ván
│   ├── ResultServer.swift    # HTTP nội bộ cho app
│   └── Info.plist
├── Shared/                   # dùng chung 2 target
│   ├── DiceResult.swift
│   └── DiceDetector.swift    # thuật toán tìm 3 ô + đếm chấm (port từ bản Python)
└── .github/workflows/build-ipa.yml
```
