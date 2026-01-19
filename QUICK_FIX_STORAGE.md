# Быстрое исправление загрузки изображений

## Проблема
Bucket `listing-images` существует, но у него **0 политик**, поэтому загрузка не работает.

## Решение (2 шага):

### Шаг 1: Выполните SQL скрипт

1. Откройте **Supabase Dashboard** → **SQL Editor**
2. Скопируйте и выполните этот SQL:

```sql
-- Удаляем старые политики (если есть)
DROP POLICY IF EXISTS "Anyone can view listing images" ON storage.objects;
DROP POLICY IF EXISTS "Authenticated users can upload listing images" ON storage.objects;
DROP POLICY IF EXISTS "Users can update their own listing images" ON storage.objects;
DROP POLICY IF EXISTS "Users can delete their own listing images" ON storage.objects;

-- Создаем политики заново
CREATE POLICY "Anyone can view listing images"
ON storage.objects FOR SELECT
USING (bucket_id = 'listing-images');

CREATE POLICY "Authenticated users can upload listing images"
ON storage.objects FOR INSERT
WITH CHECK (bucket_id = 'listing-images' AND auth.uid() IS NOT NULL);

CREATE POLICY "Users can update their own listing images"
ON storage.objects FOR UPDATE
USING (bucket_id = 'listing-images' AND auth.uid()::text = (storage.foldername(name))[1]);

CREATE POLICY "Users can delete their own listing images"
ON storage.objects FOR DELETE
USING (bucket_id = 'listing-images' AND auth.uid()::text = (storage.foldername(name))[1]);
```

3. Нажмите **Run**

### Шаг 2: Проверьте результат

1. Перейдите в **Storage** → **Buckets**
2. Убедитесь, что у `listing-images` теперь **4 политики** (как у `avatars`)
3. Попробуйте загрузить изображение снова

## Если не работает:

1. Проверьте консоль браузера (F12) на наличие ошибок
2. Убедитесь, что вы **авторизованы** в системе
3. Проверьте, что bucket помечен как **PUBLIC**








