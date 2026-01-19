# Интеграция ФИАС в проект

Этот документ описывает процесс интеграции данных ФИАС (Федеральная информационная адресная система) в проект.

## Что такое ФИАС?

ФИАС - это официальная база данных адресов России, содержащая информацию о:
- Регионах
- Районах
- Городах
- Населённых пунктах
- Улицах
- Домах

## Структура файлов

- `fias_addrobj_delta_20151105.sql` - исходный файл обновлений ФИАС в формате MySQL
- `scripts/convert_fias_to_postgres.js` - скрипт для конвертации MySQL → PostgreSQL
- `supabase/migrations/20251229000000_create_fias_tables.sql` - миграция для создания таблиц ФИАС

## Установка

### Шаг 1: Применить миграцию

```bash
# Если используете Supabase CLI
supabase migration up

# Или примените миграцию вручную через Supabase Dashboard
```

### Шаг 2: Конвертировать SQL файл

```bash
node scripts/convert_fias_to_postgres.js
```

Это создаст файл `fias_addrobj_delta_20151105_postgres.sql` в формате PostgreSQL.

### Шаг 3: Импортировать данные

**Вариант A: Через Supabase Dashboard**
1. Откройте SQL Editor в Supabase Dashboard
2. Скопируйте содержимое `fias_addrobj_delta_20151105_postgres.sql`
3. Выполните SQL запрос

**Вариант B: Через psql**
```bash
psql -h your-db-host -U postgres -d postgres -f fias_addrobj_delta_20151105_postgres.sql
```

### Шаг 4: Извлечь города

После импорта данных выполните функцию для извлечения городов:

```sql
SELECT public.extract_cities_from_fias();
```

Это заполнит таблицу `fias_cities` только городами (уровень 4) и регионами (уровень 1).

## Структура таблиц

### `fias_addrobj`
Основная таблица адресных объектов ФИАС.

**Ключевые поля:**
- `aoid` - уникальный идентификатор
- `formalname` - название объекта
- `shortname` - тип объекта (г, ул, пер и т.д.)
- `aolevel` - уровень объекта:
  - 1 = регион
  - 3 = район
  - 4 = город
  - 6 = населённый пункт
  - 7 = улица
- `aoguid` - GUID объекта
- `parentguid` - GUID родительского объекта
- `actstatus` - статус активности (1 = активен)

### `fias_cities`
Упрощённая таблица только с городами и регионами.

**Поля:**
- `id` - UUID
- `name` - название города
- `shortname` - тип (г, р-н)
- `regioncode` - код региона
- `aoguid` - GUID из ФИАС
- `aolevel` - уровень (1 или 4)

## Использование в коде

### Получить список городов

```typescript
import { supabase } from '@/integrations/supabase/client';

const { data: cities } = await supabase
  .from('fias_cities')
  .select('*')
  .eq('aolevel', 4) // только города
  .order('name');
```

### Поиск города

```typescript
const { data } = await supabase
  .from('fias_cities')
  .select('*')
  .ilike('name', `%${searchQuery}%`)
  .eq('aolevel', 4)
  .limit(20);
```

## Обновление данных

Для получения актуальных данных ФИАС:

1. Скачайте полный дамп или дельту обновлений с [basicdata.ru](https://basicdata.ru) или официального сайта ФИАС
2. Конвертируйте через скрипт `convert_fias_to_postgres.js`
3. Импортируйте в базу данных
4. Запустите `extract_cities_from_fias()` для обновления таблицы городов

## Примечания

- Файл `fias_addrobj_delta_20151105.sql` содержит только обновления от 5 ноября 2015 года
- Для полной базы данных нужно скачать полный дамп ФИАС
- Размер полной базы может быть очень большим (несколько GB)
- Рекомендуется использовать только необходимые уровни (города, регионы)

## Полезные ссылки

- [BasicData.ru](https://basicdata.ru) - удобный сервис для скачивания данных ФИАС
- [Официальный сайт ФИАС](https://fias.nalog.ru/) - официальный источник данных


