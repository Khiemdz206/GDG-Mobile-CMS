# GDG CMS — app quản lý CLB GDG on Campus HUST

App Flutter cho thành viên CLB: đăng ký/đăng nhập, xem lịch và sự kiện sắp tới, xem và sửa hồ sơ.

- **App**: Flutter, chạy Android và iOS.
- **Backend**: [Supabase](https://supabase.com) (đăng nhập + database). Cấu trúc database nằm trong `supabase/migrations/`. Cách tạo project và nối app: [docs/SUPABASE.md](docs/SUPABASE.md).

## Tiến độ

Cập nhật lần cuối: 29/11/2026. Ai làm xong một mục thì sửa bảng này trong cùng PR.

**Đã chạy được** (đã thử với Supabase thật):

| Phần | Ghi chú |
|---|---|
| Onboarding | 4 màn giới thiệu |
| Đăng ký, đăng nhập, đăng xuất | Bằng email, báo lỗi tiếng Việt |
| Giữ đăng nhập | Mở lại app vào thẳng Home |
| Trang chủ | Lịch tháng, 4 nút chức năng |
| Hồ sơ | Xem, sửa họ tên, hiện role |
| Danh sách sự kiện sắp tới | Đọc bảng `events`, dạng thẻ vuốt |

**Có giao diện, chưa có chức năng:**

| Phần | Còn thiếu |
|---|---|
| Nút Teammates, Leaderboards, Tools ở trang chủ | Bấm chưa làm gì |
| Tab Memories | Chỉ có chữ giữ chỗ |
| Chuông thông báo | Chưa làm |
| Quên mật khẩu, đăng nhập Google | Nút chưa nối chức năng |
| Đổi ảnh đại diện, ảnh bìa | Chưa có nơi lưu ảnh |
| Tham gia sự kiện | Database có bảng `event_participants`, app chưa có nút |
| Màn chi tiết sự kiện | Mở thẳng bằng đường dẫn (không qua danh sách) bị lỗi |

**Chưa làm:**

- Màn cho Leader tạo, sửa, xoá sự kiện (hiện phải thêm bằng SQL, xem [docs/SUPABASE.md](docs/SUPABASE.md)).
- Tính năng bài viết (`lib/features/post/` mới có khung).
- Bản phát hành: đang ký bằng debug key, `applicationId` vẫn là `com.example`.

## 1. Chạy app lần đầu

Làm tại thư mục gốc của repo (nơi có `pubspec.yaml`).

**Bước 1: Cài Flutter đúng phiên bản.** Nhóm dùng phiên bản ghi trong [`.fvmrc`](.fvmrc). Cách dễ nhất là dùng [FVM](https://fvm.app):

```bash
fvm install
fvm use
```

Không dùng FVM thì cài đúng bản Flutter ghi trong `.fvmrc`. Bản cũ hơn sẽ làm `flutter pub get` sửa `pubspec.lock`; **không commit thay đổi đó**.

**Bước 2: Cài thư viện.**

```bash
flutter pub get
```

Mong đợi: báo `Got dependencies!`, `git status` không thấy `pubspec.lock` bị sửa.

**Bước 3: Điền cấu hình Supabase.** Copy `env.example.json` thành `env.json`, điền URL và publishable key do người quản lý gửi. Chi tiết: [docs/SUPABASE.md](docs/SUPABASE.md#2-nối-app-với-supabase-mỗi-thành-viên-làm-trên-máy-mình). Không commit `env.json`.

**Bước 4: Chạy app.** Mở emulator Android (hoặc cắm máy thật đã bật USB debugging), rồi:

```bash
flutter run --dart-define-from-file=env.json
```

Trong VS Code chỉ cần bấm F5 (cấu hình **GDG CMS** đã truyền sẵn `env.json`). Emulator chạy nặng thì xem app trên Chrome: [mục 3](#3-xem-thử-app-của-một-pr-trên-chrome).

Mong đợi: app mở màn Onboarding. Đăng ký một tài khoản test bằng email để vào Home.

**Lỗi thường gặp**

| Lỗi | Cách xử lý |
|---|---|
| `The current Dart SDK version is ...` | Flutter cũ hơn bản trong `.fvmrc`; cài đúng bản |
| `No connected devices` | Mở emulator trước, kiểm tra bằng `flutter devices` |
| App báo "Thiếu cấu hình Supabase" | Chưa tạo `env.json` hoặc chạy thiếu `--dart-define-from-file=env.json` |
| Đăng ký xong không vào được app | Project Supabase đang bật xác minh email: mở email, bấm link, rồi đăng nhập |

## 2. Trước khi mở Pull Request

Chạy đủ 3 lệnh sau. CI trên GitHub chạy đúng các lệnh này, lệnh nào lỗi thì PR không được merge:

```bash
dart format lib test
flutter analyze --no-fatal-infos
flutter test
```

Quy trình nhánh, PR và commit message: [docs/BRANCHING_POLICY.md](docs/BRANCHING_POLICY.md). Tóm tắt:

1. Tạo nhánh từ `develop` mới nhất: `feature/...`, `fix/...`.
2. Mở PR vào `develop`, điền đủ mẫu PR.
3. Chờ CI xanh và **một người khác** approve rồi mới merge. Không tự merge PR của mình.
4. `develop` ổn định thì mở PR `develop` → `main` để phát hành.

## 3. Xem thử app của một PR trên Chrome

Muốn xem giao diện tính năng một thành viên vừa làm mà không cần emulator (emulator chạy rất nặng máy), chạy app ngay trong Chrome. Cách này cần máy đã chạy được app (làm xong mục 1).

1. Tải nhánh của PR về. Tên nhánh ghi ở đầu trang PR, ví dụ `feature/7-explore`:

   ```bash
   git fetch origin
   git switch feature/7-explore
   flutter pub get
   ```

2. Chạy app trên Chrome:

   ```bash
   flutter run -d chrome --dart-define-from-file=env.json
   ```

   Dùng VS Code thì chọn cấu hình **GDG CMS (Chrome)** ở tab Run and Debug rồi bấm F5.
3. Chrome tự mở app. Bấm **F12** rồi **Ctrl+Shift+M** (chế độ điện thoại), chọn một máy như *Pixel 7* ở thanh trên để xem đúng khung điện thoại.
4. Xem xong thì về lại nhánh của mình, ví dụ `git switch develop`.

Mong đợi: app mở màn Onboarding, đăng nhập được như trên điện thoại.

Lưu ý:

- Mỗi lần chạy, Chrome mở một hồ sơ trống nên phải đăng nhập lại.
- Chrome chỉ để xem giao diện và luồng màn hình. Tính năng dùng phần cứng (chụp/chọn ảnh, thông báo, mở link từ email) có thể chạy khác trên điện thoại. PR có những tính năng đó thì người làm phải thử trên điện thoại hoặc emulator và gửi ảnh/video vào PR.

| Lỗi | Cách xử lý |
|---|---|
| `git switch` báo `would be overwritten` | Bạn còn sửa dở chưa commit. Chạy `git stash` để cất tạm, xem xong về nhánh mình rồi chạy `git stash pop` |
| Không thấy thiết bị `chrome` | Chưa cài Chrome, hoặc chạy `flutter config --enable-web` rồi thử lại |
| Trang trắng hoặc lỗi lạ sau khi đổi nhánh | Chạy `flutter clean`, `flutter pub get` rồi chạy lại |

## 4. Cấu trúc thư mục

```
lib/
├── main.dart                 # Khởi động app, chọn màn đầu tiên theo trạng thái đăng nhập
├── core/
│   ├── config/app_config.dart     # Đọc và kiểm tra cấu hình Supabase
│   ├── network/                   # AuthService (đăng nhập), ProfileService (hồ sơ)
│   ├── router/app_router.dart     # Danh sách route (go_router)
│   ├── theme/                     # Màu, font chữ
│   └── error/error_messages.dart  # Đổi lỗi Supabase/mạng thành câu tiếng Việt
└── features/
    ├── login/ui/             # Onboarding, đăng nhập, đăng ký
    ├── main/ui/home/         # Khung chính 3 tab và trang chủ (lịch)
    ├── main/ui/profile/      # Hồ sơ, sửa hồ sơ, đăng xuất
    ├── events/data/          # Model Event và EventRepository (đọc bảng events)
    ├── events/               # Danh sách, thẻ vuốt và chi tiết sự kiện
    └── post/                 # Mới có khung, chưa dùng
supabase/migrations/          # Cấu trúc database và quyền (RLS)
web/                          # Khung để chạy app trên Chrome (chỉ dùng để xem thử)
test/                         # Test tự động (chạy bằng flutter test)
```

Thư viện chính: `supabase_flutter` (đăng nhập, database), `go_router` (điều hướng), `table_calendar`, `flutter_svg`, `google_fonts`.

## 5. Viết test

Test nằm trong `test/`, cấu trúc thư mục giống `lib/`. Test không gọi Supabase thật: tách phần logic (đọc dữ liệu trả về, kiểm tra cấu hình, đổi lỗi thành thông báo) ra hàm riêng rồi test hàm đó. Ví dụ [test/features/events/event_test.dart](test/features/events/event_test.dart) kiểm tra `Event.fromRow` với dữ liệu giống Supabase trả về.

Test phải gọi code thật của app (parse dữ liệu, xử lý lỗi, lưu token). Không viết test chỉ so một hằng số với chính nó.
