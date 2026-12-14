begin;
create table if not exists public.agenda_note_folders (
 id uuid primary key default gen_random_uuid(),
 user_id uuid not null references auth.users(id) on delete cascade,
 name text not null check (length(trim(name)) between 1 and 100),
 color text not null default '#D4A34F' check (color ~ '^#[0-9A-Fa-f]{6}$'),
 parent_id uuid references public.agenda_note_folders(id) on delete restrict,
 check (parent_id is distinct from id)
);
alter table public.agenda_notes add column if not exists folder_id uuid references public.agenda_note_folders(id) on delete restrict;
create index if not exists agenda_notes_folder_idx on public.agenda_notes(folder_id);
create index if not exists agenda_note_folders_parent_idx on public.agenda_note_folders(parent_id);
alter table public.agenda_note_folders enable row level security;
revoke all on public.agenda_note_folders from public, anon, authenticated;
grant select,insert,update,delete on public.agenda_note_folders to authenticated;
drop policy if exists folders_select on public.agenda_note_folders;
create policy folders_select on public.agenda_note_folders for select to authenticated using (user_id = '42e0d67e-081c-4663-a423-31286c8f17fb'::uuid and public.has_platform_permission('agenda','read'));
drop policy if exists folders_insert on public.agenda_note_folders;
create policy folders_insert on public.agenda_note_folders for insert to authenticated with check (user_id = '42e0d67e-081c-4663-a423-31286c8f17fb'::uuid and public.has_platform_permission('agenda','create'));
drop policy if exists folders_update on public.agenda_note_folders;
create policy folders_update on public.agenda_note_folders for update to authenticated using (user_id = '42e0d67e-081c-4663-a423-31286c8f17fb'::uuid and public.has_platform_permission('agenda','update')) with check (user_id = '42e0d67e-081c-4663-a423-31286c8f17fb'::uuid and public.has_platform_permission('agenda','update'));
drop policy if exists folders_delete on public.agenda_note_folders;
create policy folders_delete on public.agenda_note_folders for delete to authenticated using (user_id = '42e0d67e-081c-4663-a423-31286c8f17fb'::uuid and public.has_platform_permission('agenda','delete'));
notify pgrst, 'reload schema';
commit;