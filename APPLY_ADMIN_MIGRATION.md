# Применение миграции для админ-панели

## Проблема
Функции `admin_delete_listing` и `admin_update_listing_status` не найдены в базе данных.

## Решение

### Вариант 1: Через Supabase Dashboard (Рекомендуется)

1. Откройте [Supabase Dashboard](https://app.supabase.com)
2. Выберите ваш проект
3. Перейдите в **SQL Editor**
4. Создайте новый запрос
5. Скопируйте и вставьте следующий SQL код:

```sql
-- Create function for admin to delete listings
-- This function bypasses RLS by using SECURITY DEFINER
CREATE OR REPLACE FUNCTION admin_delete_listing(listing_id UUID, admin_secret TEXT)
RETURNS void
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
BEGIN
  -- Check admin secret (in production, use environment variable)
  -- For now, using a simple secret check
  IF admin_secret != 'admin_secret_01012003' THEN
    RAISE EXCEPTION 'Invalid admin secret';
  END IF;

  -- Delete the listing
  DELETE FROM public.user_listings WHERE id = listing_id;
END;
$$;

-- Create function for admin to update listing status
CREATE OR REPLACE FUNCTION admin_update_listing_status(listing_id UUID, new_status TEXT, admin_secret TEXT)
RETURNS void
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
BEGIN
  -- Check admin secret
  IF admin_secret != 'admin_secret_01012003' THEN
    RAISE EXCEPTION 'Invalid admin secret';
  END IF;

  -- Update the listing status
  UPDATE public.user_listings 
  SET status = new_status, updated_at = now()
  WHERE id = listing_id;
END;
$$;
```

6. Нажмите **Run** для выполнения запроса
7. Дождитесь подтверждения успешного выполнения

### Вариант 2: Через Supabase CLI

Если у вас установлен Supabase CLI:

```bash
supabase db push
```

Или примените конкретную миграцию:

```bash
supabase migration up
```

## Проверка

После применения миграции функции должны быть доступны. Попробуйте удалить объявление в админ-панели - ошибка должна исчезнуть.

## Важно

- Функции используют секретный ключ `admin_secret_01012003` для безопасности
- В продакшене рекомендуется использовать переменные окружения
- Функции обходят RLS (Row Level Security) через `SECURITY DEFINER`








