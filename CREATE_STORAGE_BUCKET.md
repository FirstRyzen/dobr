# Создание Storage Bucket для изображений

## Проблема
Ошибка "Bucket not found" при загрузке изображений означает, что bucket `listing-images` не создан в Supabase.

## Решение

### Вариант 1: Через Supabase Dashboard (Рекомендуется)

1. Откройте [Supabase Dashboard](https://app.supabase.com)
2. Выберите ваш проект
3. Перейдите в **Storage** в боковом меню
4. Нажмите **New bucket**
5. Заполните форму:
   - **Name**: `listing-images`
   - **Public bucket**: ✅ Включите (чтобы изображения были доступны всем)
6. Нажмите **Create bucket**

### Вариант 2: Через SQL Editor

1. Откройте Supabase Dashboard → **SQL Editor**
2. Выполните следующий SQL:

```sql
-- Create storage bucket for listing images
INSERT INTO storage.buckets (id, name, public) 
VALUES ('listing-images', 'listing-images', true)
ON CONFLICT (id) DO NOTHING;

-- Storage policies for listing images
CREATE POLICY IF NOT EXISTS "Anyone can view listing images"
ON storage.objects FOR SELECT
USING (bucket_id = 'listing-images');

CREATE POLICY IF NOT EXISTS "Authenticated users can upload listing images"
ON storage.objects FOR INSERT
WITH CHECK (bucket_id = 'listing-images' AND auth.uid() IS NOT NULL);

CREATE POLICY IF NOT EXISTS "Users can update their own listing images"
ON storage.objects FOR UPDATE
USING (bucket_id = 'listing-images' AND auth.uid()::text = (storage.foldername(name))[1]);

CREATE POLICY IF NOT EXISTS "Users can delete their own listing images"
ON storage.objects FOR DELETE
USING (bucket_id = 'listing-images' AND auth.uid()::text = (storage.foldername(name))[1]);
```

3. Нажмите **Run**

## Проверка

После создания bucket попробуйте загрузить изображение снова. Ошибка должна исчезнуть.

## Важно

- Bucket должен быть **публичным** (public: true), чтобы изображения были доступны всем пользователям
- Политики RLS должны быть настроены для загрузки авторизованными пользователями








