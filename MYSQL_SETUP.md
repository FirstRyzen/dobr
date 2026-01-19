# Переход на MySQL (схема + шаги)

Этот проект раньше использовал Supabase (Postgres + Auth + Storage).  
Теперь основой будет MySQL. В репозитории добавлена схема: `mysql_schema.sql`.

## 1) Создайте базу и пользователя

Пример (подставьте свои имена):

```sql
CREATE DATABASE dobr CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
CREATE USER 'dobr_user'@'%' IDENTIFIED BY 'strong_password';
GRANT ALL PRIVILEGES ON dobr.* TO 'dobr_user'@'%';
FLUSH PRIVILEGES;
```

## 2) Импортируйте схему

Выполните:

```bash
mysql -u dobr_user -p dobr < mysql_schema.sql
```

## 2.1) Поднимите backend API

В проект добавлен backend в папке `server/`.

```bash
cd server
npm install
```

Создайте `server/.env` (см. `server/ENV.md`), затем:

```bash
npm run dev
```

API будет доступен по адресу `http://localhost:4000`.

## 2.2) Настройте фронтенд

Создайте `.env.local` в корне проекта:

```env
VITE_API_URL=http://localhost:4000
```

## 3) Перенос данных из Supabase

Если у вас есть бэкапы из `local-data/`, импортируйте их в таблицы:

- `profiles.json` → `profiles`
- `user_listings.json` → `user_listings`
- `favorites.json` → `favorites`
- `cart_items.json` → `cart_items`
- `conversations.json` → `conversations`
- `messages.json` → `messages`
- `hidden_conversations.json` → `hidden_conversations`
- `fias_cities.json` → `fias_cities`

⚠️ Пароли Supabase **не экспортируются**, поэтому:
- потребуется отдельная миграция пользователей в `users`;
- пароли нужно сбросить/установить заново.

## 4) Хранилище файлов (аватары/фото)

Supabase Storage больше не используется.  
Нужно выбрать новый вариант: S3/MinIO/локальная папка + CDN.

## 5) Важно про код

Фронтенд сейчас обращается к Supabase напрямую.  
Чтобы полностью перейти на MySQL, нужно добавить backend API,
который будет:
- работать с MySQL;
- реализовывать авторизацию;
- отдавать/загружать файлы.

Это следующий шаг после импорта схемы.
