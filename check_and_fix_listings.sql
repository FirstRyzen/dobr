-- Диагностика и исправление проблемы с объявлениями

-- 1. Проверяем, есть ли объявления в таблице
SELECT 
  COUNT(*) as total_count,
  COUNT(*) FILTER (WHERE status = 'active') as active_count,
  COUNT(*) FILTER (WHERE status IS NULL) as null_status_count,
  COUNT(*) FILTER (WHERE status != 'active') as other_status_count
FROM public.user_listings;

-- 2. Показываем все объявления
SELECT 
  id,
  title,
  status,
  location,
  user_id,
  created_at
FROM public.user_listings
ORDER BY created_at DESC
LIMIT 20;

-- 3. Проверяем RLS политики
SELECT 
  policyname,
  cmd,
  qual,
  with_check
FROM pg_policies
WHERE schemaname = 'public'
AND tablename = 'user_listings';

-- 4. Если объявлений нет, создаем тестовое объявление
-- Сначала получаем ID первого пользователя
DO $$
DECLARE
  test_user_id UUID;
BEGIN
  -- Получаем ID первого пользователя
  SELECT id INTO test_user_id FROM auth.users LIMIT 1;
  
  IF test_user_id IS NOT NULL THEN
    -- Создаем тестовое объявление
    INSERT INTO public.user_listings (
      user_id,
      title,
      description,
      price,
      category_slug,
      location,
      status,
      price_type
    ) VALUES (
      test_user_id,
      'Тестовое объявление',
      'Это тестовое объявление для проверки отображения на сайте',
      1000,
      'electronics',
      'Москва',
      'active',
      'fixed'
    )
    ON CONFLICT DO NOTHING;
    
    RAISE NOTICE 'Тестовое объявление создано для пользователя: %', test_user_id;
  ELSE
    RAISE NOTICE 'Пользователи не найдены. Сначала создайте пользователя через регистрацию.';
  END IF;
END $$;

-- 5. Обновляем статус всех объявлений на 'active' (если они есть, но со статусом NULL)
UPDATE public.user_listings
SET status = 'active'
WHERE status IS NULL OR status = '';

-- 6. Проверяем результат
SELECT 
  id,
  title,
  status,
  location,
  created_at
FROM public.user_listings
WHERE status = 'active'
ORDER BY created_at DESC
LIMIT 10;








