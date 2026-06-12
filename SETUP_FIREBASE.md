# Hướng dẫn Firebase cho `team_task`

App Clean Architecture (domain/data/presentation) + Cubit + get_it + go_router,
data layer dùng **Firebase**: Auth · Cloud Firestore · Storage · Cloud Messaging (FCM).

---

## ✅ Trạng thái hiện tại (đã xong)

- [x] Tạo Firebase project: **`team-task-621a0`**
- [x] Cài `firebase-tools` (v15) + `flutterfire_cli`, đã `firebase login`
- [x] `flutterfire configure` → sinh `lib/firebase_options.dart` (web/android/ios/macos/windows)
- [x] `android/app/google-services.json` đã có; gradle plugin đã gắn
- [x] Code đã chỉnh: `minSdk = 23`, bật core-library-desugaring (cho local notifications),
      `FcmService` chịu lỗi (không sập khi thiếu VAPID trên web)
- [x] Đã tạo sẵn `firebase.json`, `firestore.rules`, `storage.rules`, `firestore.indexes.json`

> Android applicationId: `com.longtran.taskflow`

---

## 👉 TIẾP THEO LÀM GÌ

### Bước 1 — Bật dịch vụ trong Firebase Console (bắt buộc, làm bằng tay)

Mở https://console.firebase.google.com → chọn project **team-task-621a0**:

| Dịch vụ | Đường dẫn | Thao tác |
|---|---|---|
| **Authentication** | Build → Authentication → Get started | Tab *Sign-in method* → bật **Email/Password** → Save |
| **Firestore** | Build → Firestore Database → Create database | Region `asia-southeast1` → **Production mode** → Enable |
| **Storage** | Build → Storage → Get started | Cùng region → Done |

> Phải bật **Email/Password** thì đăng ký/đăng nhập mới chạy. Phải tạo **Firestore** thì
> project/task/comment mới lưu được.

### Bước 2 — Deploy security rules (1 lệnh, sau khi đã tạo Firestore + Storage ở Bước 1)

```bash
cd c:\Users\USER-COPRO\Desktop\develop\team_task
firebase deploy --only firestore:rules,storage --project team-task-621a0
```

(File rules đã có sẵn: `firestore.rules`, `storage.rules`.)

### Bước 3 — Chạy thử app

**Nhanh nhất — Chrome (web):** test được auth + project + task + comment.
```bash
flutter run -d chrome
```
> Trên web: FCM cần VAPID key + service worker nên push tạm thời bị bỏ qua (đã chặn không gây lỗi).
> Upload ảnh comment vẫn chạy.

**Android (đầy đủ, gồm push):** mở 1 emulator Android rồi:
```bash
flutter devices         # xem id emulator
flutter run -d <id>
```

### Bước 4 — Test luồng

1. Đăng ký 2 tài khoản (vd `a@test.com`, `b@test.com`) → mỗi tài khoản tạo 1 doc trong `users`.
2. Đăng nhập → tạo project → mở project → tạo task → đổi trạng thái (Cần làm / Đang làm / Hoàn thành) → giao việc.
3. Mở task → bình luận + đính kèm ảnh.

> Lưu ý: để tài khoản B nhìn thấy/được giao trong project của A, B phải là **member** của project.
> UI "thêm thành viên" chưa làm (use case `AddMemberUseCase` đã sẵn) — tạm thời có thể thêm uid
> của B vào mảng `members` của project trong Firestore Console để test nhiều người.

---

## Bước 5 (tuỳ chọn) — Push notification khi được giao task

Client không tự gửi push được; cần **Cloud Function** lắng nghe task thay đổi rồi gửi FCM.
App đã lưu sẵn `fcmTokens` vào `users/{uid}`.

```bash
firebase init functions          # chọn project team-task-621a0, ngôn ngữ JavaScript
cd functions && npm install firebase-admin firebase-functions
```

`functions/index.js`:
```js
const functions = require("firebase-functions");
const admin = require("firebase-admin");
admin.initializeApp();

exports.onTaskAssigned = functions.firestore
  .document("tasks/{taskId}")
  .onWrite(async (change, ctx) => {
    const after = change.after.exists ? change.after.data() : null;
    const before = change.before.exists ? change.before.data() : null;
    if (!after) return;
    const assignee = after.assigneeId;
    if (!assignee || (before && before.assigneeId === assignee)) return;

    const userDoc = await admin.firestore().doc(`users/${assignee}`).get();
    const tokens = (userDoc.data() || {}).fcmTokens || [];
    if (!tokens.length) return;

    await admin.messaging().sendEachForMulticast({
      tokens,
      notification: { title: "Bạn được giao task mới", body: after.title },
      data: { taskId: ctx.params.taskId, projectId: after.projectId },
    });
  });
```

```bash
firebase deploy --only functions
```

> Cloud Functions cần nâng project lên plan **Blaze** (trả theo dùng, có hạn mức free).
> Chưa deploy function thì mọi chức năng khác vẫn chạy bình thường, chỉ là chưa có push.

---

## Cấu trúc dữ liệu Firestore (tham khảo)

```
users/{userId}      { name, email, role, fcmTokens[] }
projects/{id}       { name, ownerId, members[], createdAt }
tasks/{id}          { title, description, projectId, assigneeId|null, status, createdAt }
                    status ∈ "todo" | "inProgress" | "done"
comments/{id}       { taskId, userId, content, attachmentUrl|null, createdAt }
```

Ảnh đính kèm lưu ở Storage path: `attachments/{taskId}/{timestamp}.{ext}`.

---

## Tóm tắt 3 việc cần làm ngay
1. **Console**: bật Email/Password, tạo Firestore, bật Storage.
2. **Deploy rules**: `firebase deploy --only firestore:rules,storage --project team-task-621a0`
3. **Chạy**: `flutter run -d chrome`
