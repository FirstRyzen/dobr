# Исправление ошибки "Forbidden use of secret API key in browser"

## Проблема

Ошибка:
```
Forbidden use of secret API key in browser
Secret API keys can only be used in a protected environment, not in the browser. 
Delete this secret API key immediately!
```

## Причина

**Service Role Key нельзя использовать в браузере!** Это критическая проблема безопасности.

Service Role Key:
- Должен использоваться ТОЛЬКО на сервере (backend)
- Никогда не должен быть в клиентском коде (frontend)
- Supabase автоматически блокирует его использование в браузере

## Решение

### Шаг 1: Удалить Service Role Key из `.env.local`

1. Откройте файл `.env.local` в корне проекта
2. **Удалите или закомментируйте** строку:
   ```
   # VITE_SUPABASE_SERVICE_ROLE_KEY=ваш_ключ_здесь
   ```
3. Сохраните файл
4. **Перезапустите dev сервер**

### Шаг 2: Применить миграцию в Supabase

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

### Шаг 3: Авторизоваться в Supabase

1. Откройте ваш сайт: `http://localhost:8081/auth`
2. Войдите в систему (или зарегистрируйтесь)
3. **Не закрывайте эту вкладку!**

### Шаг 4: Открыть админ-панель

1. В той же вкладке браузера (где вы авторизованы) откройте: `http://localhost:8081/admintver`
2. Войдите в админ-панель:
   - Логин: `admin`
   - Пароль: `01012003`

Теперь админ-панель должна работать!

## Почему Service Role Key нельзя использовать в браузере?

1. **Безопасность**: Service Role Key обходит все RLS политики и дает полный доступ к базе данных
2. **Видимость**: Код в браузере виден всем - ключ может быть украден
3. **Блокировка**: Supabase автоматически блокирует использование Service Role Key в браузере

## Альтернативное решение: Backend API

Если вам действительно нужен Service Role Key, создайте backend API:

1. Создайте серверный API (Node.js, Python, etc.)
2. Используйте Service Role Key ТОЛЬКО на сервере
3. Создайте API endpoints для админ-панели
4. Вызывайте эти endpoints из браузера

Но для большинства случаев достаточно использовать обычный клиент с авторизацией и правильными RLS политиками.

## Проверка

После выполнения шагов:
1. Убедитесь, что Service Role Key удален из `.env.local`
2. Dev сервер перезапущен
3. Вы авторизованы в Supabase
4. Миграция применена
5. Админ-панель работает без ошибок

## Если не работает

1. Проверьте консоль браузера (F12) - не должно быть ошибок о Service Role Key
2. Убедитесь, что вы авторизованы в Supabase (проверьте вкладку Application → Local Storage)
3. Проверьте, что миграция применена (Supabase Dashboard → Authentication → Policies)

