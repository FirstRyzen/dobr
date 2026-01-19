# Инструкция по применению миграции для bucket 'avatars'

## Проблема
Bucket 'avatars' не найден в Supabase Storage. Это необходимо для загрузки фотографий профиля.

## Решение

### Способ 1: Через Supabase Dashboard (Рекомендуется)

1. Откройте [Supabase Dashboard](https://app.supabase.com)
2. Выберите ваш проект
3. Перейдите в раздел **SQL Editor** (в левом меню)
4. Скопируйте содержимое файла `supabase/migrations/20251220000000_add_avatars_bucket.sql`
5. Вставьте SQL-код в редактор
6. Нажмите **Run** (или `Ctrl+Enter` / `Cmd+Enter`)

### Способ 2: Через Supabase CLI

Если у вас установлен Supabase CLI:

```bash
supabase db push
```

Или примените конкретную миграцию:

```bash
supabase migration up
```

### Способ 3: Прямой SQL запрос

Выполните следующий SQL в Supabase Dashboard → SQL Editor:

```sql
-- Create storage bucket for avatars
INSERT INTO storage.buckets (id, name, public) 
VALUES ('avatars', 'avatars', true)
ON CONFLICT (id) DO NOTHING;

-- Drop existing policies if they exist
DROP POLICY IF EXISTS "Anyone can view avatars" ON storage.objects;
DROP POLICY IF EXISTS "Authenticated users can upload avatars" ON storage.objects;
DROP POLICY IF EXISTS "Users can update their own avatars" ON storage.objects;
DROP POLICY IF EXISTS "Users can delete their own avatars" ON storage.objects;

-- Storage policies for avatars
CREATE POLICY "Anyone can view avatars"
ON storage.objects FOR SELECT
USING (bucket_id = 'avatars');

CREATE POLICY "Authenticated users can upload avatars"
ON storage.objects FOR INSERT
WITH CHECK (bucket_id = 'avatars' AND auth.uid() IS NOT NULL);

CREATE POLICY "Users can update their own avatars"
ON storage.objects FOR UPDATE
USING (bucket_id = 'avatars' AND auth.uid()::text = (storage.foldername(name))[1]);

CREATE POLICY "Users can delete their own avatars"
ON storage.objects FOR DELETE
USING (bucket_id = 'avatars' AND auth.uid()::text = (storage.foldername(name))[1]);
```

## Проверка

После применения миграции:

1. Перейдите в **Storage** → **Buckets** в Supabase Dashboard
2. Убедитесь, что bucket `avatars` существует
3. Попробуйте загрузить фотографию профиля снова

## Примечание

Если у вас нет прав на выполнение SQL запросов, обратитесь к администратору проекта Supabase.


