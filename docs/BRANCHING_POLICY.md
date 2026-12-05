# 📑 QUY ĐỊNH PHÂN NHÁNH (BRANCHING POLICY) - GDG CMS PROJECT

Tài liệu này hướng dẫn cách quản lý luồng code (Git Flow) dành cho các lập trình viên tham gia phát triển dự án GDG CMS. Mục tiêu là đảm bảo tính ổn định của mã nguồn, dễ dàng tra cứu lịch sử và tối ưu hóa phối hợp nhóm.

## 1. Mô hình Phân nhánh (GitFlow Model)

Dự án áp dụng mô hình **GitFlow cải tiến**, tách biệt rõ ràng giữa môi trường phát triển và môi trường ổn định.  

### 🔹 Các nhánh chính (Long-lived Branches)
* **`main`**:
    * Chứa mã nguồn sạch nhất, đã qua kiểm thử (Production-ready).
    * **Quy tắc:** Tuyệt đối không commit trực tiếp. Chỉ nhận code từ các nhánh `hotfix/` hoặc `develop` thông qua Pull Request.
* **`develop`**:
    * Nhánh tích hợp chính (Integration branch).
    * Nơi tập hợp tất cả các tính năng mới đã hoàn thiện để chuẩn bị cho các bản release tiếp theo.

## 2. Các nhánh tạm thời (Short-lived Branches)

Mọi tác vụ lập trình phải được thực hiện trên các nhánh phụ. Tên nhánh phải tuân thủ tiền tố quy định:

### 🧩 Nhánh Tính năng (`feature/`)
Dùng để phát triển các module hoặc tính năng mới.
* **Cấu trúc:** `feature/<số issue>-<mô tả ngắn>`
* **Ví dụ:** `feature/7-explore`, `feature/9-forgot-password`, `feature/4-home-calendar`

### 🛠️ Nhánh Sửa lỗi (`fix/`)
Dùng để sửa các lỗi (bugs) phát hiện trên nhánh `develop`.
* **Ví dụ:** `fix/21-login-overflow`, `fix/token-refresh-logic`

### 🚨 Nhánh Sửa lỗi khẩn cấp (`hotfix/`)
Dùng để sửa các lỗi nghiêm trọng ảnh hưởng trực tiếp đến người dùng trên nhánh `main`.
* **Ví dụ:** `hotfix/crash-on-ios-startup`

## 3. Quy trình làm một issue (dành cho thành viên)

Mỗi issue làm trên **một nhánh riêng**, rồi mở PR vào `develop`. Không push thẳng lên `develop` hay `main` (GitHub đã chặn). Chạy các lệnh dưới đây tại thư mục gốc repo (nơi có `pubspec.yaml`). Ví dụ dưới đây là issue #7 Explore.

**Bước 1: Nhận việc.** Mở issue được giao trong tab **Issues** (hoặc bảng **Projects**), kiểm tra tên mình ở mục *Assignees*. Chưa rõ yêu cầu thì hỏi ngay bằng comment trong issue.

**Bước 2: Tạo nhánh từ `develop` mới nhất.**

```bash
git switch develop
git pull origin develop
git switch -c feature/7-explore
```

Mong đợi: `git branch` hiện dấu `*` ở `feature/7-explore`.

**Bước 3: Code, chạy thử, commit.** Chạy app như [README mục 1](../README.md#1-chạy-app-lần-đầu). Làm xong một phần nhỏ thì commit một lần:

```bash
git status
git add .
git commit -m "feat(explore): tìm thành viên theo tên"
```

Trước `git add`, xem `git status`: **không bao giờ** được có `env.json`; `pubspec.lock` chỉ được đổi khi bạn thêm thư viện.

**Dữ liệu giả** (khi issue ghi chưa nối Supabase): để trong một file riêng của tính năng, ví dụ `lib/features/memories/data/fake_memories.dart`, không viết thẳng trong widget. Khi nối Supabase chỉ cần thay file này bằng code đọc database, màn hình không phải sửa.

**Bước 4: Kiểm tra giống CI.** CI chạy đúng 3 lệnh này, lệnh nào lỗi thì PR không merge được:

```bash
dart format lib test
flutter analyze --no-fatal-infos
flutter test
```

`dart format` có sửa file thì commit thêm một lần.

**Bước 5: Lấy code mới của `develop`** (khi người khác đã merge trong lúc bạn làm):

```bash
git fetch origin
git merge origin/develop
```

Có xung đột (conflict): VS Code tô các đoạn bị trùng, chọn giữ đoạn đúng, rồi `git add .` và `git commit`. Không chắc giữ đoạn nào thì hỏi người quản lý, đừng xoá code của người khác.

**Bước 6: Đẩy nhánh lên GitHub.**

```bash
git push -u origin feature/7-explore
```

Những lần sau trên cùng nhánh chỉ cần `git push`.

**Bước 7: Mở Pull Request.** Trên GitHub bấm **Compare & pull request**.

- *base*: `develop`, *compare*: nhánh của bạn.
- Tiêu đề viết giống commit message.
- Điền đủ mẫu PR. Phần mô tả ghi `Closes #7` để issue tự đóng khi PR được merge.
- Có thay đổi giao diện thì dán ảnh chụp hoặc video.
- *Reviewers*: chọn người quản lý.

**Bước 8: Sửa theo review.**

- CI đỏ: ở cuối PR bấm **Details** để xem bước nào lỗi, sửa trên máy, commit, `git push`.
- Reviewer chọn *Request changes*: sửa trên **cùng nhánh**, commit, `git push`. PR tự cập nhật, **không mở PR mới**. Sửa xong comment nào thì trả lời hoặc bấm *Resolve conversation*.

**Bước 9: Sau khi PR được merge.** Người quản lý bấm merge, bạn không tự merge. Sau đó trên máy:

```bash
git switch develop
git pull origin develop
git branch -D feature/7-explore
```

Rồi quay lại Bước 1 với issue tiếp theo.

Muốn xem giao diện PR của người khác thì chạy nhánh đó trên Chrome: [README mục 3](../README.md#3-xem-thử-app-của-một-pr-trên-chrome).

**Cần thêm bảng hoặc cột trong database:** không tự sửa trong Supabase Dashboard. Ghi rõ cần gì vào issue, người quản lý viết file migration ([docs/SUPABASE.md mục 4](SUPABASE.md#4-thay-đổi-database)).

**Lỗi thường gặp**

| Lỗi | Cách xử lý |
|---|---|
| `git push` báo `protected branch` hoặc `GH013` | Bạn đang ở `develop`/`main`. Chạy `git switch -c feature/<số>-<tên>` (commit đi theo sang nhánh mới) rồi push nhánh đó |
| CI đỏ ở bước *Check formatting* | Chạy `dart format lib test`, commit, `git push` |
| CI đỏ ở bước *Analyze* hoặc *Test* | Chạy lệnh đó trên máy, sửa đúng dòng báo lỗi |
| `pubspec.lock` bị sửa dù không thêm thư viện | Sai bản Flutter. Chạy `git restore pubspec.lock`, cài đúng bản trong `.fvmrc` |
| PR báo *This branch has conflicts* | Làm Bước 5 rồi `git push` |

## 4. Quy ước Commit Message (Conventional Commits)

Để dễ dàng tra cứu lịch sử, commit message phải tuân thủ cấu trúc:
`<type>: <mô tả ngắn bằng tiếng Việt hoặc tiếng Anh>`

* `feat`: Một tính năng mới.
* `fix`: Sửa một lỗi (bug).
* `docs`: Thay đổi tài liệu, comment.
* `style`: Thay đổi format code, UI (không ảnh hưởng logic).
* `refactor`: Cơ cấu lại mã nguồn (ví dụ: chuyển đổi cấu trúc thư mục).
* `chore`: Các thay đổi nhỏ về build system hoặc thư viện (ví dụ: nâng cấp Kotlin).

> **Ví dụ:** `feat: thêm nút ẩn/hiện mật khẩu trong login screen`

