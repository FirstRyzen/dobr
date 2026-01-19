# Исправление проблемы с видимостью объявлений

## Проблема
Объявления создаются, но не отображаются на главной странице.

## Возможные причины

### 1. Проблема с RLS политиками

Политика "Anyone can view active listings" должна позволять просматривать объявления со статусом "active".

Проверьте в Supabase Dashboard → Authentication → Policies:
- Политика должна быть активна
- Условие: `status = 'active' OR auth.uid() = user_id`

### 2. Статус объявлений

Убедитесь, что объявления создаются со статусом "active":
- В коде `CreateListing.tsx` статус устанавливается как `"active"`
- Проверьте в Supabase Dashboard → Table Editor → `user_listings`

### 3. Проверка через консоль браузера

1. Откройте консоль браузера (F12)
2. Перейдите на главную страницу
3. Проверьте логи:
   - "Fetching listings with query:" - должен показать параметры запроса
   - "Listings query result:" - должен показать результат запроса
   - Если есть ошибки - они будут в консоли

### 4. Проверка в Supabase

1. Откройте Supabase Dashboard → Table Editor
2. Выберите таблицу `user_listings`
3. Проверьте:
   - Есть ли записи в таблице
   - Какой статус у объявлений (должен быть "active")
   - Есть ли данные в полях (title, price, etc.)

### 5. Проверка RLS политик через SQL

Выполните в SQL Editor:

```sql
-- Проверяем политики
SELECT policyname, cmd, qual 
FROM pg_policies 
WHERE schemaname = 'public' 
AND tablename = 'user_listings';

-- Проверяем объявления
SELECT id, title, status, created_at 
FROM public.user_listings 
ORDER BY created_at DESC 
LIMIT 10;
```

### 6. Временное решение (для тестирования)

Если нужно быстро проверить, можно временно изменить запрос, чтобы показывать все объявления (не только active):

В `src/pages/Index.tsx` закомментируйте строку:
```typescript
// .eq("status", "active")
```

**Внимание:** Это только для тестирования! Не оставляйте это в продакшене.

## Решение

1. Проверьте консоль браузера на наличие ошибок
2. Проверьте, что объявления создаются со статусом "active"
3. Проверьте RLS политики в Supabase
4. Убедитесь, что таблица `user_listings` существует и содержит данные








