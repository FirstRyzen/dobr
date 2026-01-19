# Быстрый старт: Интеграция ФИАС

## Что было сделано

✅ Создана миграция для таблиц ФИАС (`supabase/migrations/20251229000000_create_fias_tables.sql`)
✅ Создан скрипт конвертации MySQL → PostgreSQL (`scripts/convert_fias_to_postgres.js`)
✅ Создан хук для работы с городами (`src/hooks/useFiasCities.tsx`)
✅ Обновлён `CitySelector` для использования данных из БД
✅ Создана документация (`FIAS_INTEGRATION.md`)

## Быстрая установка

### 1. Примените миграцию

```bash
# Через Supabase CLI
supabase migration up

# Или через Supabase Dashboard → SQL Editor
# Скопируйте содержимое: supabase/migrations/20251229000000_create_fias_tables.sql
```

### 2. Конвертируйте и импортируйте данные

```bash
# Конвертация
node scripts/convert_fias_to_postgres.js

# Импорт через Supabase Dashboard → SQL Editor
# Откройте файл: fias_addrobj_delta_20151105_postgres.sql
# Скопируйте и выполните SQL
```

### 3. Извлеките города

В Supabase SQL Editor выполните:

```sql
SELECT public.extract_cities_from_fias();
```

## Как это работает

1. **CitySelector** автоматически пытается загрузить города из таблицы `fias_cities`
2. Если данных нет, используется статический список городов (обратная совместимость)
3. Поиск работает в реальном времени через Supabase

## Проверка работы

1. Откройте приложение
2. Кликните на селектор города
3. Введите название города
4. Если данные импортированы, вы увидите результаты из ФИАС

## Важные замечания

⚠️ Файл `fias_addrobj_delta_20151105.sql` содержит только **обновления** от 2015 года, не полную базу!

Для полной базы:
1. Скачайте полный дамп ФИАС с [basicdata.ru](https://basicdata.ru)
2. Конвертируйте через скрипт
3. Импортируйте в базу
4. Запустите `extract_cities_from_fias()`

## Структура

- `fias_addrobj` - полная таблица адресных объектов
- `fias_cities` - упрощённая таблица только с городами (для быстрого поиска)

## Поддержка

Подробная документация: `FIAS_INTEGRATION.md`


