# Быстрое исправление админ-панели

## Проблема
Админ-панель не работает, не загружаются данные, ошибки 401.

## Быстрое решение (3 шага)

### Шаг 1: Применить миграцию в Supabase

1. Откройте [Supabase Dashboard](https://app.supabase.com)
2. Выберите ваш проект
3. Перейдите в **SQL Editor**
4. Скопируйте и выполните этот SQL:

```sql
-- Allow authenticated users to view pending listings for moderation
DROP POLICY IF EXISTS "Authenticated users can view pending listings" ON public.user_listings;
CREATE POLICY "Authenticated users can view pending listings"
ON public.user_listings FOR SELECT
USING (
  status = 'pending' AND auth.uid() IS NOT NULL
);

-- Allow authenticated users to view all listings (for admin panel)
DROP POLICY IF EXISTS "Authenticated users can view all listings for moderation" ON public.user_listings;
CREATE POLICY "Authenticated users can view all listings for moderation"
ON public.user_listings FOR SELECT
USING (auth.uid() IS NOT NULL);

-- Allow authenticated users to view all conversations for moderation
DROP POLICY IF EXISTS "Authenticated users can view all conversations for moderation" ON public.conversations;
CREATE POLICY "Authenticated users can view all conversations for moderation"
ON public.conversations FOR SELECT
USING (auth.uid() IS NOT NULL);

-- Allow authenticated users to view all messages for moderation
DROP POLICY IF EXISTS "Authenticated users can view all messages for moderation" ON public.messages;
CREATE POLICY "Authenticated users can view all messages for moderation"
ON public.messages FOR SELECT
USING (auth.uid() IS NOT NULL);

-- Allow authenticated users to view all profiles for moderation
DROP POLICY IF EXISTS "Authenticated users can view all profiles for moderation" ON public.profiles;
CREATE POLICY "Authenticated users can view all profiles for moderation"
ON public.profiles FOR SELECT
USING (auth.uid() IS NOT NULL);
```

5. Нажмите **Run** (или F5)

### Шаг 2: Авторизоваться в Supabase

1. Откройте ваш сайт: `http://localhost:8081/auth`
2. Войдите в систему (или зарегистрируйтесь)
3. **Не закрывайте эту вкладку!**

### Шаг 3: Открыть админ-панель

1. В той же вкладке браузера (где вы авторизованы) откройте: `http://localhost:8081/admintver`
2. Войдите в админ-панель:
   - Логин: `admin`
   - Пароль: `01012003`

Теперь админ-панель должна работать!

## Альтернативное решение: Service Role Key

Если вы хотите, чтобы админ-панель работала без авторизации:

1. Откройте Supabase Dashboard → Settings → API
2. Скопируйте **service_role** key
3. Создайте файл `.env.local` в корне проекта
4. Добавьте:
   ```
   VITE_SUPABASE_SERVICE_ROLE_KEY=ваш_service_role_key_здесь
   ```
5. **Перезапустите dev сервер** (это важно!)

После этого админ-панель будет работать без авторизации в Supabase.

## Проверка

После выполнения шагов:
1. Откройте админ-панель
2. Войдите с логином и паролем
3. Проверьте, что данные загружаются (объявления, статистика)
4. Проверьте, что нет ошибок 401 в консоли (F12)

## Если не работает

1. Откройте консоль браузера (F12)
2. Проверьте ошибки
3. Убедитесь, что:
   - Миграция применена (проверьте в Supabase Dashboard → Authentication → Policies)
   - Вы авторизованы в Supabase (или настроен Service Role Key)
   - Dev сервер перезапущен после изменения `.env.local`

Подробнее: см. `FIX_ADMIN_401_ERROR.md`

