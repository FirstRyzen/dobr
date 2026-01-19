# 🚀 Быстрая настройка Supabase

## Что нужно выполнить в Supabase Dashboard

### 1️⃣ Откройте SQL Editor
- Перейдите на https://supabase.com/dashboard
- Выберите ваш проект
- Откройте **SQL Editor** в левом меню

### 2️⃣ Выполните SQL скрипты (по порядку)

#### Скрипт 1: `create_profiles_table.sql`
**Что делает:** Создает таблицу профилей пользователей
- Копируйте весь файл `create_profiles_table.sql`
- Вставьте в SQL Editor
- Нажмите **RUN** (или Ctrl+Enter)

#### Скрипт 2: `create_all_missing_tables.sql`
**Что делает:** Создает таблицы избранного и корзины
- Копируйте весь файл `create_all_missing_tables.sql`
- Вставьте в SQL Editor
- Нажмите **RUN**

#### Скрипт 3: `create_conversations_table.sql`
**Что делает:** Создает таблицы для чатов и сообщений
- Копируйте весь файл `create_conversations_table.sql`
- Вставьте в SQL Editor
- Нажмите **RUN**

#### Скрипт 4: `fix_storage_policies.sql`
**Что делает:** Настраивает загрузку изображений
- Копируйте весь файл `fix_storage_policies.sql`
- Вставьте в SQL Editor
- Нажмите **RUN**

### 3️⃣ Настройте Redirect URLs

1. Откройте **Project Settings** → **Auth**
2. Прокрутите до **URL Configuration**
3. В поле **Redirect URLs** добавьте:
   ```
   http://localhost:8081/reset-password
   http://localhost:8081/
   ```
4. Если используете Wi-Fi, добавьте также:
   ```
   http://ВАШ_IP:8081/reset-password
   http://ВАШ_IP:8081/
   ```
   (Замените `ВАШ_IP` на ваш IP адрес, например `192.168.1.100`)

5. Нажмите **Save**

### 4️⃣ Проверьте Email настройки

1. В **Project Settings** → **Auth** → **Email Auth**
2. Убедитесь, что включено:
   - ✅ **Enable Email Signup**
3. Проверьте **Email Templates** → **Reset Password** - должен быть активен

### 5️⃣ Проверьте Storage

1. Откройте **Storage** в левом меню
2. Убедитесь, что bucket `listing-images` существует
3. Если нет - создайте:
   - **New bucket**
   - Название: `listing-images`
   - Public: ✅ включено

## ✅ Проверка

После выполнения всех шагов:
1. Обновите страницу в браузере (F5)
2. Проверьте консоль - не должно быть ошибок 404
3. Попробуйте зарегистрироваться
4. Попробуйте создать объявление

## 📝 Где найти файлы SQL?

Все SQL файлы находятся в корне проекта:
- `create_profiles_table.sql`
- `create_all_missing_tables.sql`
- `create_conversations_table.sql`
- `fix_storage_policies.sql`

## ⚠️ Важно

- Выполняйте скрипты **по порядку**
- Скрипты можно выполнять **несколько раз** - они безопасны
- После каждого скрипта проверяйте результат в консоли Supabase








