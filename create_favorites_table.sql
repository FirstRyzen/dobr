-- Создание таблицы favorites и всех необходимых объектов
-- Выполните этот SQL в Supabase Dashboard → SQL Editor

-- Создаем таблицу favorites, если её нет
CREATE TABLE IF NOT EXISTS public.favorites (
  id UUID NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
  user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  listing_id UUID NOT NULL REFERENCES public.user_listings(id) ON DELETE CASCADE,
  created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now(),
  UNIQUE(user_id, listing_id)
);

-- Включаем RLS
ALTER TABLE public.favorites ENABLE ROW LEVEL SECURITY;

-- Удаляем старые политики, если они есть
DROP POLICY IF EXISTS "Users can view their own favorites" ON public.favorites;
DROP POLICY IF EXISTS "Users can add to their own favorites" ON public.favorites;
DROP POLICY IF EXISTS "Users can remove from their own favorites" ON public.favorites;

-- Создаем политики RLS для favorites
CREATE POLICY "Users can view their own favorites"
ON public.favorites FOR SELECT
USING (auth.uid() = user_id);

CREATE POLICY "Users can add to their own favorites"
ON public.favorites FOR INSERT
WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can remove from their own favorites"
ON public.favorites FOR DELETE
USING (auth.uid() = user_id);

-- Создаем индексы для производительности
CREATE INDEX IF NOT EXISTS idx_favorites_user_id ON public.favorites(user_id);
CREATE INDEX IF NOT EXISTS idx_favorites_listing_id ON public.favorites(listing_id);
CREATE INDEX IF NOT EXISTS idx_favorites_user_listing ON public.favorites(user_id, listing_id);

-- Проверяем результат
SELECT 
  table_name, 
  column_name, 
  data_type,
  is_nullable
FROM information_schema.columns 
WHERE table_schema = 'public' 
AND table_name = 'favorites'
ORDER BY ordinal_position;

-- Проверяем политики RLS
SELECT 
  policyname, 
  cmd, 
  qual 
FROM pg_policies 
WHERE schemaname = 'public' 
AND tablename = 'favorites';








