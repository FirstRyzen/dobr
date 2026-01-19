# Руководство по локальному сохранению данных

## Обзор

Эта система позволяет сохранять все данные из Supabase локально на вашем компьютере для:
- Резервного копирования
- Офлайн-доступа
- Анализа данных
- Миграции на другой сервер

## Быстрый старт

### 1. Настройка переменных окружения

Создайте файл `.env.local` в корне проекта:

```env
VITE_SUPABASE_URL=https://your-project.supabase.co
VITE_SUPABASE_PUBLISHABLE_KEY=your_anon_key
SUPABASE_SERVICE_ROLE_KEY=your_service_role_key
```

**Где получить Service Role Key:**
1. Откройте [Supabase Dashboard](https://app.supabase.com)
2. Выберите ваш проект
3. Перейдите в **Settings** → **API**
4. Скопируйте **service_role** key (секретный ключ!)

⚠️ **ВНИМАНИЕ:** Service Role Key дает полный доступ к базе данных. НЕ публикуйте его!

### 2. Экспорт данных

#### Экспорт только пользователей

```bash
npm run export:users
```

Создаст:
- `local-data/users-export.json` - данные в JSON
- `local-data/users-export.md` - данные в читаемом формате

#### Полное резервное копирование

```bash
npm run backup
```

или

```bash
npm run export:all
```

Создаст папку `local-data/backups/backup-YYYY-MM-DD-HH-MM-SS/` с:
- Все таблицы базы данных
- Пользователи
- Сводный файл

## Структура папок

```
local-data/
├── users-export.json          # Экспорт пользователей (JSON)
├── users-export.md            # Экспорт пользователей (Markdown)
└── backups/
    ├── backup-2024-12-22-10-30-00/
    │   ├── profiles.json
    │   ├── user_listings.json
    │   ├── cart_items.json
    │   ├── favorites.json
    │   ├── conversations.json
    │   ├── messages.json
    │   ├── auth-users.json
    │   └── summary.json
    └── backup-2024-12-22-14-15-00/
        └── ...
```

## Автоматическое резервное копирование

### Windows

Создайте задачу в Планировщике заданий:

1. Откройте Планировщик заданий
2. Создайте новую задачу
3. Настройте:
   - **Триггер:** Ежедневно в 2:00
   - **Действие:** Запустить программу
   - **Программа:** `node`
   - **Аргументы:** `C:\путь\к\проекту\scripts\export-all-data.js`
   - **Рабочая папка:** `C:\путь\к\проекту`

Или через PowerShell:

```powershell
schtasks /create /tn "Supabase Backup" /tr "cd C:\путь\к\проекту && node scripts/export-all-data.js" /sc daily /st 02:00
```

### Linux/Mac

Добавьте в crontab (`crontab -e`):

```bash
# Ежедневное резервное копирование в 2:00
0 2 * * * cd /путь/к/проекту && /usr/bin/node scripts/export-all-data.js >> /путь/к/проекту/local-data/backup.log 2>&1
```

## Восстановление данных

### Из резервной копии

1. Откройте Supabase Dashboard → SQL Editor
2. Выберите нужную таблицу
3. Используйте JSON файлы для импорта данных

Пример восстановления пользователей:

```sql
-- Внимание: это пример, адаптируйте под вашу структуру
INSERT INTO profiles (user_id, full_name, role, city)
SELECT 
  (data->>'id')::uuid,
  data->>'full_name',
  data->>'role',
  data->>'city'
FROM json_array_elements('[
  {"id": "...", "full_name": "...", "role": "admin", "city": "Москва"}
]'::json);
```

## Безопасность

- ✅ Папка `local-data/` добавлена в `.gitignore`
- ✅ Файлы с паролями не сохраняются (пароли зашифрованы в Supabase)
- ⚠️ Service Role Key храните только в `.env.local` (не коммитьте!)
- ⚠️ Регулярно делайте резервные копии
- ⚠️ Храните резервные копии в безопасном месте

## Обновление LOGINPASSWORD.md

После экспорта пользователей:

1. Откройте `local-data/users-export.md`
2. Скопируйте информацию о пользователях
3. Вставьте в `LOGINPASSWORD.md` в раздел "Существующие учетные записи"
4. Добавьте пароли вручную (они не экспортируются по соображениям безопасности)

## Часто задаваемые вопросы

**Q: Можно ли экспортировать пароли?**  
A: Нет, пароли хранятся в зашифрованном виде в Supabase Auth и не могут быть экспортированы.

**Q: Как часто делать резервные копии?**  
A: Рекомендуется ежедневно для продакшена, еженедельно для разработки.

**Q: Где хранить резервные копии?**  
A: Локально на компьютере + облачное хранилище (Google Drive, Dropbox, etc.)

**Q: Можно ли автоматизировать?**  
A: Да, используйте планировщик задач вашей ОС (см. раздел "Автоматическое резервное копирование").

---

*Последнее обновление: 2024-12-22*









