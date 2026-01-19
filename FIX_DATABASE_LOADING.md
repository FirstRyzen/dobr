# 🔧 Решение проблемы: не загружаются данные из БД

## Диагностика проблемы

### Шаг 1: Проверьте консоль браузера

1. Откройте сайт в браузере
2. Нажмите F12 (открыть DevTools)
3. Перейдите на вкладку **Console**
4. Найдите ошибки (красные сообщения)

### Шаг 2: Проверьте вкладку Network

1. В DevTools перейдите на вкладку **Network**
2. Обновите страницу (F5)
3. Найдите запросы к Supabase (должны быть запросы к `*.supabase.co`)
4. Проверьте статус запросов:
   - **200** - запрос успешен
   - **401/403** - проблема с правами доступа (RLS)
   - **404** - таблица не найдена
   - **CORS error** - проблема с CORS

## Возможные причины и решения

### 1. Проблема с RLS политиками (Row Level Security)

**Симптомы:**
- Ошибка: `permission denied`, `policy violation`, `RLS`
- Статус: 401 или 403

**Решение:**

1. Откройте Supabase Dashboard: https://app.supabase.com
2. Выберите ваш проект
3. Перейдите в **Authentication** → **Policies**
4. Найдите таблицу `user_listings`
5. Убедитесь, что есть политика для чтения:

```sql
-- Политика для чтения активных объявлений
CREATE POLICY "Anyone can view active listings"
ON user_listings
FOR SELECT
USING (status = 'active' OR auth.uid() = user_id);
```

6. Если политики нет, создайте её через SQL Editor:

```sql
-- Включить RLS
ALTER TABLE user_listings ENABLE ROW LEVEL SECURITY;

-- Политика для чтения (все могут видеть активные объявления)
CREATE POLICY "Anyone can view active listings"
ON user_listings
FOR SELECT
USING (status = 'active' OR auth.uid() = user_id);

-- Политика для создания (авторизованные пользователи)
CREATE POLICY "Users can create listings"
ON user_listings
FOR INSERT
WITH CHECK (auth.uid() = user_id);

-- Политика для обновления (только свои объявления)
CREATE POLICY "Users can update own listings"
ON user_listings
FOR UPDATE
USING (auth.uid() = user_id);
```

### 2. Проблема с CORS

**Симптомы:**
- Ошибка: `CORS policy`, `Access-Control-Allow-Origin`
- Запросы блокируются браузером

**Решение:**

1. Откройте Supabase Dashboard
2. Перейдите в **Settings** → **API**
3. В разделе **CORS** добавьте ваш домен:
   - `https://otdelkapro69.ru`
   - `https://www.otdelkapro69.ru` (если используется)
4. Нажмите **Save**

### 3. Таблица не найдена

**Симптомы:**
- Ошибка: `relation "user_listings" does not exist`, `not found`, `schema cache`
- Статус: 404

**Решение:**

1. Откройте Supabase Dashboard
2. Перейдите в **SQL Editor**
3. Выполните миграции из папки `supabase/migrations/`
4. Или выполните скрипт `create_user_listings_table.sql`

### 4. Неправильные переменные окружения

**Симптомы:**
- Ошибка: `Invalid API key`, `Unauthorized`
- Сайт показывает предупреждение о настройках Supabase

**Решение:**

1. Проверьте файл `.env.local` в корне проекта
2. Убедитесь, что переменные указаны правильно:
   ```env
   VITE_SUPABASE_URL=https://your-project-id.supabase.co
   VITE_SUPABASE_PUBLISHABLE_KEY=your_anon_key_here
   ```
3. Получите правильные значения:
   - Откройте Supabase Dashboard
   - Перейдите в **Settings** → **API**
   - Скопируйте **Project URL** → вставьте в `VITE_SUPABASE_URL`
   - Скопируйте **anon public** key → вставьте в `VITE_SUPABASE_PUBLISHABLE_KEY`
4. **ВАЖНО:** После изменения `.env.local` пересоберите проект:
   ```bash
   npm run build
   ```
5. Загрузите обновленные файлы на сервер

### 5. Проблема с сетью или подключением

**Симптомы:**
- Ошибка: `network error`, `timeout`, `Failed to fetch`
- Запросы не доходят до сервера

**Решение:**

1. Проверьте интернет-соединение
2. Проверьте, что Supabase проект активен (не приостановлен)
3. Проверьте файрвол/антивирус (может блокировать запросы)
4. Попробуйте другой браузер или режим инкогнито

## Быстрая проверка

### Проверка 1: Настройки Supabase

```javascript
// Откройте консоль браузера (F12) и выполните:
console.log('Supabase URL:', import.meta.env.VITE_SUPABASE_URL);
console.log('Supabase Key:', import.meta.env.VITE_SUPABASE_PUBLISHABLE_KEY?.substring(0, 20) + '...');
```

Если значения `undefined` или `placeholder` - переменные не встроены в сборку.

### Проверка 2: Подключение к Supabase

```javascript
// В консоли браузера:
import { supabase } from '@/integrations/supabase/client';
const { data, error } = await supabase.from('user_listings').select('count').limit(1);
console.log('Test query:', { data, error });
```

Если ошибка - проверьте RLS политики и CORS.

### Проверка 3: Таблица существует

```javascript
// В консоли браузера:
const { data, error } = await supabase.from('user_listings').select('*').limit(1);
console.log('Table check:', { data, error });
```

Если ошибка "relation does not exist" - выполните миграции.

## Пошаговая инструкция по исправлению

1. **Проверьте консоль браузера (F12)**
   - Найдите точную ошибку
   - Скопируйте сообщение об ошибке

2. **Определите тип проблемы:**
   - RLS политики → см. раздел 1
   - CORS → см. раздел 2
   - Таблица не найдена → см. раздел 3
   - Неправильные ключи → см. раздел 4

3. **Исправьте проблему** согласно инструкции

4. **Пересоберите проект:**
   ```bash
   npm run build
   ```

5. **Загрузите обновленные файлы на сервер**

6. **Очистите кеш браузера** (Ctrl+Shift+Delete)

7. **Проверьте результат**

## Если проблема сохраняется

1. Проверьте логи Supabase:
   - Supabase Dashboard → **Logs** → **API Logs**
   - Найдите запросы к `user_listings`
   - Проверьте статус и ошибки

2. Проверьте настройки проекта:
   - Supabase Dashboard → **Settings** → **API**
   - Убедитесь, что проект активен
   - Проверьте лимиты запросов

3. Обратитесь в поддержку:
   - Supabase: https://supabase.com/support
   - Или создайте issue в документации

## Полезные ссылки

- [Supabase RLS документация](https://supabase.com/docs/guides/auth/row-level-security)
- [Supabase CORS настройки](https://supabase.com/docs/guides/api/api-cors)
- [Supabase миграции](https://supabase.com/docs/guides/database/migrations)

---

**Важно:** После исправления проблем обязательно пересоберите проект (`npm run build`) и загрузите обновленные файлы на сервер!

