# 🔧 Настройка переменных окружения

## Проблема: Сайт не работает

Если сайт не работает, скорее всего не настроены переменные окружения для Supabase.

## Решение: Создайте файл .env.local

### Шаг 1: Создайте файл

Создайте файл `.env.local` в корне проекта (рядом с `package.json`).

### Шаг 2: Добавьте переменные

Откройте файл `.env.local` и добавьте следующие строки:

```env
VITE_SUPABASE_URL=https://your-project-id.supabase.co
VITE_SUPABASE_PUBLISHABLE_KEY=your_anon_key_here
```

### Шаг 3: Получите значения из Supabase

1. Откройте [Supabase Dashboard](https://app.supabase.com)
2. Выберите ваш проект (или создайте новый)
3. Перейдите в **Settings** → **API**
4. Найдите раздел **Project URL**:
   - Скопируйте URL (например: `https://abcdefghijklmnop.supabase.co`)
   - Вставьте в `.env.local` вместо `https://your-project-id.supabase.co`

5. Найдите раздел **Project API keys**:
   - Найдите ключ с названием **anon** или **public**
   - Скопируйте этот ключ
   - Вставьте в `.env.local` вместо `your_anon_key_here`

### Шаг 4: Пример готового файла

Ваш `.env.local` должен выглядеть примерно так:

```env
VITE_SUPABASE_URL=https://abcdefghijklmnop.supabase.co
VITE_SUPABASE_PUBLISHABLE_KEY=eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImFiY2RlZmdoaWprbG1ub3AiLCJyb2xlIjoiYW5vbiIsImlhdCI6MTYxNjIzOTAyMiwiZXhwIjoxOTMxODE1MDIyfQ.example
```

### Шаг 5: Перезапустите сервер

**ВАЖНО:** После создания или изменения `.env.local` нужно перезапустить dev сервер!

1. Остановите текущий сервер (Ctrl+C)
2. Запустите снова: `npm run dev` или `start.bat`

## Опционально: Service Role Key

Если вы хотите использовать админ-панель, добавьте также:

```env
VITE_SUPABASE_SERVICE_ROLE_KEY=your_service_role_key_here
```

⚠️ **ВНИМАНИЕ:** Service Role Key - это секретный ключ! Не публикуйте его!

Получить его можно в том же разделе Supabase Dashboard → Settings → API → **service_role** key.

## Опционально: Support User ID (для чата с поддержкой)

Если вы хотите использовать функцию "Чат с поддержкой" на странице сообщений, добавьте:

```env
VITE_SUPPORT_USER_ID=your-support-user-uuid-here
```

### Как получить Support User ID:

1. Откройте [Supabase Dashboard](https://app.supabase.com)
2. Выберите ваш проект
3. Перейдите в **Authentication** → **Users**
4. Создайте нового пользователя для поддержки (или используйте существующего)
5. Скопируйте **UUID** пользователя (формат: `123e4567-e89b-12d3-a456-426614174000`)
6. Вставьте UUID в `.env.local` вместо `your-support-user-uuid-here`

**Пример:**
```env
VITE_SUPPORT_USER_ID=123e4567-e89b-12d3-a456-426614174000
```

⚠️ **Примечание:** Если `VITE_SUPPORT_USER_ID` не настроен, функция "Чат с поддержкой" будет недоступна, но остальные функции приложения будут работать нормально.

## Проверка

После настройки:

1. Откройте сайт в браузере
2. Откройте консоль разработчика (F12)
3. Перейдите на вкладку **Console**
4. Не должно быть ошибок "SUPABASE_URL не настроен"

## Дополнительная настройка Supabase

После настройки `.env.local` вам также нужно:

1. Выполнить SQL миграции (см. `QUICK_SUPABASE_SETUP.md`)
2. Настроить Redirect URLs в Supabase Dashboard
3. Создать Storage bucket для изображений

Подробнее: см. `QUICK_SUPABASE_SETUP.md`

