-- Memories: ảnh thành viên đăng lên tab Memories (issue #10).
--
-- Gồm:
--   public.memories        mỗi dòng là một ảnh: người đăng, đường dẫn ảnh, caption
--   bucket "memories"      nơi lưu file ảnh (Supabase Storage), không công khai
--
-- Cách app dùng:
--   1. Tải ảnh lên bucket "memories" theo đường dẫn "<id người đăng>/<tên file>",
--      ví dụ "3f2a.../9b1c....jpg". Mỗi người chỉ ghi được vào thư mục mang id của mình.
--   2. Thêm một dòng vào public.memories với image_path là đường dẫn ở bước 1.
--   3. Muốn hiện ảnh thì xin link tạm bằng createSignedUrl(image_path, ...).
--      Bucket không công khai nên phải đăng nhập mới xem được ảnh.
--
-- Nguyên tắc quyền (RLS):
--   - Phải đăng nhập mới xem được ảnh và danh sách ảnh.
--   - Mỗi người chỉ đăng, sửa caption, xoá ảnh của chính mình.
--   - Leader/Admin xoá được mọi ảnh (gỡ ảnh không phù hợp).

-- ---------------------------------------------------------------------------
-- memories
-- ---------------------------------------------------------------------------
create table public.memories (
  id          uuid primary key default gen_random_uuid(),
  user_id     uuid not null references public.profiles (id) on delete cascade
              default auth.uid(),
  image_path  text not null unique check (char_length(image_path) between 1 and 300),
  caption     text not null default '' check (char_length(caption) <= 500),
  created_at  timestamptz not null default now(),
  -- Ảnh phải nằm trong thư mục của chính người đăng.
  constraint memories_image_in_owner_folder
    check (split_part(image_path, '/', 1) = user_id::text)
);

comment on table public.memories is 'Ảnh thành viên đăng ở tab Memories. File ảnh nằm trong bucket "memories".';

-- Lưới ảnh xếp mới nhất trước.
create index memories_created_at_idx on public.memories (created_at desc);
create index memories_user_idx on public.memories (user_id);

alter table public.memories enable row level security;

create policy memories_read on public.memories
  for select to authenticated
  using (true);

create policy memories_insert_self on public.memories
  for insert to authenticated
  with check (user_id = (select auth.uid()));

create policy memories_update_self on public.memories
  for update to authenticated
  using (user_id = (select auth.uid()))
  with check (user_id = (select auth.uid()));

create policy memories_delete_self_or_leader on public.memories
  for delete to authenticated
  using (user_id = (select auth.uid()) or (select private.is_leader()));

-- Chỉ cho sửa caption; người đăng và đường dẫn ảnh không đổi được.
revoke all on public.memories from anon;
revoke update on public.memories from authenticated;
grant update (caption) on public.memories to authenticated;

-- ---------------------------------------------------------------------------
-- Storage: bucket "memories"
-- ---------------------------------------------------------------------------
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values (
  'memories',
  'memories',
  false,
  5242880,  -- 5 MB mỗi ảnh
  array['image/jpeg', 'image/png', 'image/webp', 'image/heic']
);

create policy memories_files_read on storage.objects
  for select to authenticated
  using (bucket_id = 'memories');

create policy memories_files_upload_own_folder on storage.objects
  for insert to authenticated
  with check (
    bucket_id = 'memories'
    and (storage.foldername(name))[1] = (select auth.uid())::text
  );

create policy memories_files_delete_own_or_leader on storage.objects
  for delete to authenticated
  using (
    bucket_id = 'memories'
    and (
      (storage.foldername(name))[1] = (select auth.uid())::text
      or (select private.is_leader())
    )
  );
