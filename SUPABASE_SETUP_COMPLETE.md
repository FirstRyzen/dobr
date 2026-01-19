# Полная инструкция по настройке Supabase

## 📋 Что нужно выполнить в Supabase Dashboard

### Шаг 1: Откройте Supabase Dashboard
1. Перейдите на https://supabase.com/dashboard
2. Выберите ваш проект
3. Откройте **SQL Editor** в левом меню

### Шаг 2: Выполните SQL скрипты (в указанном порядке)

#### 1. Создание таблицы `profiles`
**Файл:** `create_profiles_table.sql`

Выполните этот скрипт первым. Он создаст:
- Таблицу `profiles` для хранения профилей пользователей
- Политики RLS (Row Level Security)
- Триггеры для автоматического создания профилей
- Индексы для производительности

#### 2. Создание таблиц `favorites` и `cart_items`
**Файл:** `create_all_missing_tables.sql`

Этот скрипт создаст обе таблицы за один раз:
- Таблицу `favorites` для избранных объявлений
- Таблицу `cart_items` для корзины покупок
- Все необходимые политики RLS
- Индексы для производительности

#### 3. Создание таблиц `conversations`, `messages`, `group_members`
**Файл:** `create_conversations_table.sql`

Выполните этот скрипт для работы чатов:
- Таблицу `conversations` для переписок
- Таблицу `messages` для сообщений
- Таблицу `group_members` для групповых чатов
- Все необходимые политики RLS
- Настройку Realtime для сообщений

#### 4. Настройка Storage для изображений
**Файл:** `fix_storage_policies.sql`

Выполните этот скрипт для загрузки изображений:
- Создание bucket `listing-images` (если не существует)
- Политики доступа для загрузки и просмотра изображений

### Шаг 3: Настройка Email и Redirect URLs

1. Откройте **Project Settings** → **Auth** в левом меню
2. Прокрутите до раздела **URL Configuration**
3. В поле **Redirect URLs** добавьте (каждую с новой строки):
   ```
   http://localhost:8081/reset-password
   http://localhost:8081/
   http://YOUR_IP_ADDRESS:8081/reset-password
   http://YOUR_IP_ADDRESS:8081/
   ```
   Замените `YOUR_IP_ADDRESS` на ваш IP адрес (например, `192.168.1.100`)

4. В разделе **Email Auth** убедитесь, что включено:
   - ✅ **Enable Email Signup**
   - ✅ **Enable Email Confirmations** (опционально, можно отключить для разработки)

5. В разделе **Email Templates** проверьте шаблон **Reset Password**:
   - Должен быть активен
   - Должен содержать правильный redirect URL

### Шаг 4: Проверка таблиц

После выполнения всех скриптов проверьте, что таблицы созданы:

1. Откройте **Table Editor** в левом меню
2. Вы должны увидеть следующие таблицы:
   - ✅ `profiles`
   - ✅ `user_listings`
   - ✅ `favorites`
   - ✅ `cart_items`
   - ✅ `conversations`
   - ✅ `messages`
   - ✅ `group_members`

### Шаг 5: Проверка RLS политик

1. Откройте **Authentication** → **Policies** в левом меню
2. Для каждой таблицы должны быть политики:
   - **profiles**: Users can view/insert/update their own profile
   - **favorites**: Users can view/add/remove their own favorites
   - **cart_items**: Users can view/add/update/remove their own cart items
   - **conversations**: Users can view/create their own conversations
   - **messages**: Users can view/send/delete their own messages

### Шаг 6: Настройка Storage (если еще не сделано)

1. Откройте **Storage** в левом меню
2. Проверьте, что bucket `listing-images` существует
3. Если нет, создайте его:
   - Нажмите **New bucket**
   - Название: `listing-images`
   - Public bucket: ✅ (включено)
   - File size limit: 5MB (или больше)
   - Allowed MIME types: `image/*`

## 🔍 Проверка после настройки

После выполнения всех шагов:

1. **Обновите страницу** в приложении (F5)
2. **Проверьте консоль браузера** - не должно быть ошибок 404 для таблиц
3. **Попробуйте зарегистрироваться** - должен создаться профиль
4. **Попробуйте создать объявление** - должна работать загрузка изображений
5. **Попробуйте добавить в избранное** - должна работать функция избранного
6. **Попробуйте восстановить пароль** - должен отправляться email

## ⚠️ Важные замечания

- **Порядок выполнения скриптов важен** - выполняйте их в указанном порядке
- **Скрипты идемпотентные** - их можно выполнять несколько раз без ошибок
- **Не удаляйте данные** - скрипты не удаляют существующие данные
- **Проверяйте логи** - если что-то не работает, проверьте логи в Supabase Dashboard → Logs

## 📝 Быстрая справка по файлам

- `create_profiles_table.sql` - Профили пользователей
- `create_all_missing_tables.sql` - Избранное и корзина
- `create_conversations_table.sql` - Чаты и сообщения
- `fix_storage_policies.sql` - Загрузка изображений

## 🆘 Если что-то не работает

1. Проверьте консоль браузера - там будут ошибки
2. Проверьте логи в Supabase Dashboard → Logs
3. Убедитесь, что все скрипты выполнены успешно
4. Проверьте, что Redirect URLs правильно настроены
5. Очистите кеш браузера (Ctrl+Shift+Delete)








