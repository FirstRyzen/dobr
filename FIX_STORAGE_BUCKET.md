# Исправление проблемы с загрузкой изображений

## Проблема
Bucket создан, но загрузка все еще не работает.

## Пошаговая диагностика

### Шаг 1: Проверьте, что bucket действительно создан

1. Откройте Supabase Dashboard → **Storage**
2. Убедитесь, что bucket `listing-images` виден в списке
3. Если его нет - создайте заново

### Шаг 2: Проверьте настройки bucket

Bucket должен быть:
- **Public**: ✅ Включен (чтобы изображения были доступны всем)
- **File size limit**: Достаточно большой (например, 50MB)
- **Allowed MIME types**: `image/*` или оставьте пустым для всех типов

### Шаг 3: Проверьте политики RLS

Выполните в SQL Editor:

```sql
-- Проверьте существующие политики
SELECT * FROM storage.objects WHERE bucket_id = 'listing-images' LIMIT 1;

-- Удалите старые политики (если есть конфликты)
DROP POLICY IF EXISTS "Anyone can view listing images" ON storage.objects;
DROP POLICY IF EXISTS "Authenticated users can upload listing images" ON storage.objects;
DROP POLICY IF EXISTS "Users can update their own listing images" ON storage.objects;
DROP POLICY IF EXISTS "Users can delete their own listing images" ON storage.objects;

-- Создайте политики заново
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

### Шаг 4: Проверьте консоль браузера

1. Откройте консоль браузера (F12)
2. Попробуйте загрузить изображение
3. Проверьте логи:
   - Должно быть: "Buckets: [...]"
   - Должно быть: "listing-images bucket exists: true"
   - Если false - bucket не создан
   - Проверьте ошибки загрузки

### Шаг 5: Проверьте авторизацию

Убедитесь, что вы авторизованы:
- Войдите в систему перед загрузкой изображений
- Проверьте, что `user` не null в консоли

### Шаг 6: Альтернативное решение

Если ничего не помогает, попробуйте использовать другой bucket или создайте его с другим именем и обновите код.








