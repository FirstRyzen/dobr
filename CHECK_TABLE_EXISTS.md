# Проверка существования таблицы user_listings

## Проблема
Ошибка: "Could not find the table 'public.user_listings' in the schema cache"

## Решение

### Шаг 1: Проверьте таблицу в Supabase Dashboard

1. Откройте **Supabase Dashboard** → **Table Editor**
2. Проверьте, есть ли таблица `user_listings` в списке
3. Если таблицы нет - нужно применить миграции

### Шаг 2: Примените миграции через SQL Editor

1. Откройте **Supabase Dashboard** → **SQL Editor**
2. Выполните этот SQL для создания таблицы:

```sql
-- Создаем таблицу user_listings, если её нет
CREATE TABLE IF NOT EXISTS public.user_listings (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID REFERENCES auth.users(id) ON DELETE CASCADE NOT NULL,
  title TEXT NOT NULL,
  description TEXT,
  price INTEGER NOT NULL DEFAULT 0,
  price_type TEXT DEFAULT 'fixed',
  category_slug TEXT NOT NULL,
  subcategory TEXT,
  location TEXT NOT NULL DEFAULT 'Москва',
  image_url TEXT,
  images TEXT[] DEFAULT '{}',
  status TEXT DEFAULT 'active',
  views_count INTEGER DEFAULT 0,
  phone TEXT,
  max_quantity INTEGER DEFAULT 1,
  created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now(),
  updated_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now()
);

-- Включаем RLS
ALTER TABLE public.user_listings ENABLE ROW LEVEL SECURITY;

-- Создаем политики (если их нет)
DO $$
BEGIN
  -- Политика для просмотра
  IF NOT EXISTS (
    SELECT 1 FROM pg_policies 
    WHERE schemaname = 'public' 
    AND tablename = 'user_listings' 
    AND policyname = 'Anyone can view active listings'
  ) THEN
    CREATE POLICY "Anyone can view active listings"
    ON public.user_listings FOR SELECT
    USING (status = 'active' OR auth.uid() = user_id);
  END IF;

  -- Политика для вставки
  IF NOT EXISTS (
    SELECT 1 FROM pg_policies 
    WHERE schemaname = 'public' 
    AND tablename = 'user_listings' 
    AND policyname = 'Users can insert their own listings'
  ) THEN
    CREATE POLICY "Users can insert their own listings"
    ON public.user_listings FOR INSERT
    WITH CHECK (auth.uid() = user_id);
  END IF;

  -- Политика для обновления
  IF NOT EXISTS (
    SELECT 1 FROM pg_policies 
    WHERE schemaname = 'public' 
    AND tablename = 'user_listings' 
    AND policyname = 'Users can update their own listings'
  ) THEN
    CREATE POLICY "Users can update their own listings"
    ON public.user_listings FOR UPDATE
    USING (auth.uid() = user_id);
  END IF;

  -- Политика для удаления
  IF NOT EXISTS (
    SELECT 1 FROM pg_policies 
    WHERE schemaname = 'public' 
    AND tablename = 'user_listings' 
    AND policyname = 'Users can delete their own listings'
  ) THEN
    CREATE POLICY "Users can delete their own listings"
    ON public.user_listings FOR DELETE
    USING (auth.uid() = user_id);
  END IF;
END $$;
```

3. Нажмите **Run**

### Шаг 3: Обновите типы TypeScript (если используете локальный Supabase CLI)

Если у вас установлен Supabase CLI локально:

```bash
npx supabase gen types typescript --project-id YOUR_PROJECT_ID > src/integrations/supabase/types.ts
```

Или просто перезапустите сервер разработки - типы должны обновиться автоматически.

### Шаг 4: Проверьте результат

1. Перейдите в **Table Editor** → убедитесь, что таблица `user_listings` существует
2. Попробуйте создать объявление снова
3. Проверьте консоль браузера на наличие ошибок

## Если проблема осталась

1. Проверьте, что вы используете правильный проект Supabase
2. Убедитесь, что переменные окружения `.env.local` настроены правильно
3. Перезапустите сервер разработки (`npm run dev`)








