-- Создание таблицы user_listings и политик RLS
-- Выполните этот SQL в Supabase Dashboard → SQL Editor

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

-- Удаляем старые политики (если есть)
DROP POLICY IF EXISTS "Anyone can view active listings" ON public.user_listings;
DROP POLICY IF EXISTS "Users can insert their own listings" ON public.user_listings;
DROP POLICY IF EXISTS "Users can update their own listings" ON public.user_listings;
DROP POLICY IF EXISTS "Users can delete their own listings" ON public.user_listings;

-- Создаем политики
CREATE POLICY "Anyone can view active listings"
ON public.user_listings FOR SELECT
USING (status = 'active' OR auth.uid() = user_id);

CREATE POLICY "Users can insert their own listings"
ON public.user_listings FOR INSERT
WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can update their own listings"
ON public.user_listings FOR UPDATE
USING (auth.uid() = user_id);

CREATE POLICY "Users can delete their own listings"
ON public.user_listings FOR DELETE
USING (auth.uid() = user_id);

-- Создаем функцию для обновления updated_at
CREATE OR REPLACE FUNCTION public.update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = now();
  RETURN NEW;
END;
$$ LANGUAGE plpgsql SET search_path = public;

-- Создаем триггер для автоматического обновления updated_at
DROP TRIGGER IF EXISTS update_user_listings_updated_at ON public.user_listings;
CREATE TRIGGER update_user_listings_updated_at
  BEFORE UPDATE ON public.user_listings
  FOR EACH ROW EXECUTE FUNCTION public.update_updated_at_column();

-- Проверяем результат
SELECT 
  table_name, 
  column_name, 
  data_type 
FROM information_schema.columns 
WHERE table_schema = 'public' 
AND table_name = 'user_listings'
ORDER BY ordinal_position;








