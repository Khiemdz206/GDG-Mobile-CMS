# GDG CMS — app quản lý CLB GDG on Campus HUST

App Flutter cho thành viên CLB: đăng ký/đăng nhập, xem lịch và sự kiện sắp tới, xem và sửa hồ sơ.

- **App**: Flutter, chạy Android và iOS.
- **Backend**: [Supabase](https://supabase.com) (đăng nhập + database). Cấu trúc database nằm trong `supabase/migrations/`. Cách tạo project và nối app: [docs/SUPABASE.md](docs/SUPABASE.md).

## Tiến độ

Cập nhật lần cuối: 23/12/2026. Ai làm xong một mục thì sửa bảng này trong cùng PR.

**Đã chạy được** (đã thử với Supabase thật):

| Phần | Ghi chú |
|---|---|
| Onboarding | 4 màn giới thiệu |
| Đăng ký, đăng nhập, đăng xuất | Bằng email, báo lỗi tiếng Việt |
| Giữ đăng nhập | Mở lại app vào thẳng Home |
| Trang chủ | Lịch tháng, 4 nút chức năng |
| Hồ sơ | Giao diện mới theo Figma (ảnh bìa, avatar, Display name, Username, Team — giai đoạn 1 dùng dữ liệu giả, chưa nối Supabase) |

**Có giao diện, chưa có chức năng:**

| Phần | Còn thiếu |
|---|---|
| Meetings (#5) | Đã có hàng Upcoming Events cuộn ngang, danh sách Upcoming Meetings, avatar mẫu, mở chi tiết và trạng thái rỗng. Đang dùng `fake_events.dart`; chưa nối Supabase. Nút **+** mở chi tiết ở trạng thái đã tham gia (#6). |
| Màn Explore (Teammates) | Đang dùng dữ liệu giả, chưa nối Supabase |
| Nút Leaderboards, Tools ở trang chủ | Bấm mở màn tạm, chưa có giao diện |
| Tab Memories | Đã có lưới ảnh 3 cột (#10) và màn đăng ảnh `/memories/new` (#18) với dữ liệu giả; chưa nối Supabase Storage, chưa có màn xem chi tiết ảnh |
| Chuông thông báo | Chưa làm |
| Chi tiết sự kiện (#6) | Mở từ danh sách hoặc bằng `/events/detail?id=fake-1`, id sai hiện thông báo. Đang dùng dữ liệu giả, chưa nối Supabase |
| Tham gia sự kiện (#6) | Nút + đổi số người ngay trên màn, đóng là mất; chưa lưu vào bảng `event_participants` |
| Quên mật khẩu (#9) | Popup gửi email đặt lại và màn đặt mật khẩu mới `/reset-password` đã có. Cần thêm Redirect URLs trên Supabase (`gdgcms://reset-password` và địa chỉ web) rồi mới thử trọn luồng được |
| Đăng nhập Google | Nút chưa nối chức năng |
| Đổi ảnh đại diện, ảnh bìa | Chưa có nơi lưu ảnh |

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

**Dùng Android Studio trên Windows:** mở thư mục gốc repo, vào **Settings → Languages & Frameworks → Flutter**, chọn đường dẫn Flutter SDK đúng bản trong `.fvmrc` (ví dụ `D:\programming\flutter-3.41.6`). Trong **Tools → SDK Manager → SDK Tools**, cài **Android SDK Command-line Tools**. Chọn Java 21 cho Gradle nếu Android Studio đang dùng Java mới hơn; có thể đặt bằng `flutter config --jdk-dir="đường dẫn JDK 21"` trong Terminal tại thư mục gốc repo. JDK là bộ công cụ Java dùng để build Android.

Mở **Tools → Device Manager**, chạy giả lập, rồi chọn thiết bị đó trên thanh công cụ. Chọn cấu hình chạy **GDG CMS** (đã có trong `.run/`) và bấm **Run**. Mong đợi: app mở Onboarding khi `env.json` hợp lệ. Chưa có URL/key thì xin người quản lý theo [docs/SUPABASE.md](docs/SUPABASE.md); app sẽ báo cấu hình thiếu/sai cho đến khi điền đủ.

Mong đợi: app mở màn Onboarding. Đăng ký một tài khoản test bằng email để vào Home.

**Lỗi thường gặp**

| Lỗi | Cách xử lý |
|---|---|
| `The current Dart SDK version is ...` | Flutter cũ hơn bản trong `.fvmrc`; cài đúng bản |
| `No connected devices` | Mở emulator trước, kiểm tra bằng `flutter devices` |
| `device offline` | Trong Device Manager, chọn **Cold Boot** cho giả lập (khởi động lại, không dùng trạng thái lưu trước). Không cần xoá dữ liệu máy ảo. |
| Lỗi Java/Gradle với Java 25 | Dùng JDK 21 rồi chạy lại; không nâng Gradle chỉ để khớp Java trên máy mình |
| `'C:\Users\Tên' is not recognized` hoặc SDK path có dấu cách | Cài Flutter/Android SDK vào đường dẫn không có dấu cách, chọn lại Flutter SDK trong Settings và chạy `flutter config --android-sdk="đường dẫn Android SDK"` |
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
│   ├── widgets/                   # Widget dùng chung nhiều tính năng
│   └── error/error_messages.dart  # Đổi lỗi Supabase/mạng thành câu tiếng Việt
└── features/
    ├── login/ui/             # Onboarding, đăng nhập, đăng ký, quên mật khẩu
    ├── main/ui/home/ui/      # Khung chính 3 tab và trang chủ (lịch)
    ├── main/ui/profile/ui/   # Hồ sơ, sửa hồ sơ, đăng xuất
    ├── events/data/          # Model Event, EventRepository, sự kiện giả
    ├── events/ui/            # Danh sách, chi tiết, Meetings, form tạo/sửa sự kiện
    ├── memories/             # Tab Memories: lưới ảnh, xem ảnh, đăng ảnh
    ├── explore/              # Tìm thành viên (nút Teammates)
    ├── leaderboards/         # Bảng xếp hạng
    ├── tools/                # Sản phẩm của GDGoC-HUST
    ├── settings/             # Cài đặt
    └── post/                 # Mới có khung, chưa dùng
supabase/migrations/          # Cấu trúc database và quyền (RLS)
web/                          # Khung để chạy app trên Chrome (chỉ dùng để xem thử)
test/                         # Test tự động (chạy bằng flutter test)
```

Thư viện chính: `supabase_flutter` (đăng nhập, database), `go_router` (điều hướng), `table_calendar`, `flutter_svg`, `google_fonts`.

### Code mới để ở đâu

Mỗi tính năng là một thư mục trong `lib/features/`, bên trong chỉ có 2 phần:

```
lib/features/<tính năng>/
├── data/          # dữ liệu giả (giai đoạn 1), sau này là model và code đọc Supabase
└── ui/            # mỗi màn một file: <tên>_screen.dart
    └── widgets/   # widget nhỏ chỉ tính năng này dùng
```

- Tên file tiếng Anh, chữ thường, nối bằng `_`, ví dụ `explore_screen.dart`.
- File màn dài quá khoảng 300 dòng thì tách bớt phần ra `ui/widgets/`.
- Màu và chữ lấy từ `lib/core/theme/`, không tự viết mã màu mới.
- Ảnh mẫu để thẳng trong `assets/images/`. Thư mục con sẽ không được app đọc.
- Đừng tạo thư mục `model/`, `providers/`, `domain/`, `presentation/` mới. Một số thư mục rỗng tên như vậy là từ trước, không làm theo.

### File của từng issue

File màn và route đã tạo sẵn, đang hiện chữ "Đang làm ở issue #...". Bạn chỉ sửa file của mình, cộng thêm route của mình trong `app_router.dart` nếu cần.

| Issue | Người | File của bạn | File có sẵn cần sửa |
|---|---|---|---|
| #4 Trang chủ | Tuấn | `main/ui/home/ui/widgets/day_events_list.dart` | `main/ui/home/ui/homepage.dart` |
| #5 Màn Meeting | Lâm | `events/ui/meetings_screen.dart` | Route `/events` đã dùng màn Meetings; màn thẻ vuốt cũ đã xoá |
| #6 Meeting Information | Quyền | `events/ui/event_detail_screen.dart` | |
| #7 Explore | Mạnh | `explore/ui/explore_screen.dart` | |
| #8 Profile | Kiên | `main/ui/profile/ui/profile_screen.dart`, widget con trong `main/ui/profile/ui/widgets/` | |
| #9 Quên mật khẩu | Huy | `login/ui/forgot_password_dialog.dart` | Màn đặt mật khẩu mới: `login/ui/reset_password_screen.dart` |
| #10 Lưới Memories | Minh | `memories/ui/memories_screen.dart` | |
| #11 Xem ảnh, cảm xúc | Minh | `memories/ui/memory_detail_screen.dart` | |
| #11 Bình luận | Quyền | `memories/ui/widgets/comment_section.dart` | |
| #12 Dark mode | Huy | `core/theme/` | `main.dart` |
| #13 Tạo sự kiện | Tuấn | `events/ui/event_form_screen.dart` | |
| #13 Sửa, xoá sự kiện | Lâm | Dùng lại `events/ui/event_form_screen.dart` sau khi phần tạo đã merge | |
| #18 Đăng ảnh | Kiên | `memories/ui/post_memory_screen.dart` | |
| #20 Leaderboards | Mạnh | `leaderboards/ui/leaderboards_screen.dart` | |
| #21 Tools | Mạnh | `tools/ui/tools_screen.dart` | |
| #22 Settings | Mạnh | `settings/ui/settings_screen.dart` | |

Đường dẫn trên tính từ `lib/features/` (riêng `core/` và `main.dart` tính từ `lib/`).

**Dữ liệu giả dùng chung**: sự kiện ở `events/data/fake_events.dart` (#4, #5, #6, #13), ảnh ở `memories/data/fake_memories.dart` (#10, #11, #18). Cần thêm mục thì thêm vào đó. Cần thêm trường cho `Event` hoặc `Memory` thì báo nhóm trước, mỗi lần một người sửa.

## 5. Viết test

Test nằm trong `test/`, cấu trúc thư mục giống `lib/`. Test không gọi Supabase thật: tách phần logic (đọc dữ liệu trả về, kiểm tra cấu hình, đổi lỗi thành thông báo) ra hàm riêng rồi test hàm đó. Ví dụ [test/features/events/event_test.dart](test/features/events/event_test.dart) kiểm tra `Event.fromRow` với dữ liệu giống Supabase trả về.

Test phải gọi code thật của app (parse dữ liệu, xử lý lỗi, lưu token). Không viết test chỉ so một hằng số với chính nó.
