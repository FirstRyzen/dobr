# 🔍 Диагностика проблем на production

## Проблема: На localhost работает, на production не работает

### Возможные причины:

1. **Переменные окружения не встроены в сборку**
   - `.env.local` не был создан перед сборкой
   - Сборка была сделана без `.env.local`
   - На production загружена старая сборка

2. **Кэш браузера**
   - Браузер использует старые JS файлы
   - Нужно очистить кэш или сделать hard refresh (Ctrl+Shift+R)

3. **Проблемы с хостингом reg.ru**
   - Лимиты на количество запросов
   - Проблемы с сетью
   - Блокировка WebSocket соединений

## Диагностика

### Шаг 1: Проверьте консоль браузера на production

1. Откройте сайт на production: `https://otdelkapro69.ru`
2. Нажмите F12 (открыть DevTools)
3. Перейдите на вкладку **Console**
4. Ищите ошибки:
   - `❌ SUPABASE_URL не настроен!` - переменные не встроены в сборку
   - `❌ SUPABASE_URL использует placeholder значение!` - сборка сделана без .env.local
   - `Request timeout` - проблема с сетью или WebSocket

### Шаг 2: Проверьте переменные окружения

В консоли браузера выполните:

```javascript
console.log('Supabase URL:', import.meta.env.VITE_SUPABASE_URL);
console.log('Supabase Key:', import.meta.env.VITE_SUPABASE_PUBLISHABLE_KEY?.substring(0, 20) + '...');
```

**Если значения:**
- `undefined` - переменные не встроены в сборку
- `placeholder` - сборка сделана без .env.local
- Правильные значения - проблема в другом месте

### Шаг 3: Проверьте Network tab

1. Откройте вкладку **Network** в DevTools
2. Обновите страницу (F5)
3. Найдите запросы к `*.supabase.co`
4. Проверьте статусы:
   - **200** - успешно
   - **401/403** - проблема авторизации
   - **Pending** - запрос завис (проблема с WebSocket или сетью)
   - **Timeout** - таймаут запроса

## Решение

### Если переменные не встроены в сборку:

1. **Убедитесь, что `.env.local` существует:**
   ```bash
   # Проверьте наличие файла
   dir .env.local
   ```

2. **Проверьте содержимое `.env.local`:**
   ```env
   VITE_SUPABASE_URL=https://your-project-id.supabase.co
   VITE_SUPABASE_PUBLISHABLE_KEY=your_key_here
   ```

3. **Пересоберите проект:**
   ```bash
   npm run build
   ```
   Или используйте скрипт:
   ```bash
   .\deploy-regru.bat
   ```

4. **Загрузите обновленную папку `dist` на сервер**

### Если проблема с кэшем:

1. **Очистите кэш браузера:**
   - Chrome: Ctrl+Shift+Delete → Очистить кэш
   - Или используйте режим инкогнито

2. **Сделайте hard refresh:**
   - Windows: Ctrl+Shift+R
   - Mac: Cmd+Shift+R

### Если проблема с WebSocket:

1. Проверьте, что WebSocket не зависает в "Pending"
2. Если зависает - это нормально после наших оптимизаций
3. Realtime теперь подключается только при необходимости (в чатах)

## Проверка после исправления

После пересборки и загрузки на сервер:

1. Откройте сайт в режиме инкогнито (чтобы избежать кэша)
2. Откройте консоль (F12)
3. Проверьте, что нет ошибок `❌ SUPABASE_URL не настроен!`
4. Проверьте, что переменные окружения правильные
5. Проверьте Network tab - запросы должны завершаться успешно

## Если проблема остаётся

1. Сделайте скриншот консоли браузера с ошибками
2. Сделайте скриншот Network tab с запросами к Supabase
3. Проверьте, что `.env.local` существует и содержит правильные значения
4. Проверьте, что сборка была сделана после создания `.env.local`

---

## Проблема: 404/Not Found для статических файлов (CSS/JS)

### Возможные причины:

1. **Файлы не загружены на сервер**
2. **Сборка устарела или пересобрана с новыми хэшами**
3. **Сервер не настроен для SPA**
4. **Неправильная базовая директория (base) в сборке**

## Диагностика

### Шаг 1: Проверьте, что файлы реально есть на сервере

На сервере должны существовать файлы, которые запрашиваются в Network табе:

```bash
ls -la /var/www/erumarket.ru/assets/
ls -la /var/www/erumarket.ru/assets/js/
ls -la /var/www/erumarket.ru/assets/css/
```

### Шаг 2: Сравните имена файлов в `index.html` и на сервере

Если в `index.html` указан файл:
```
/assets/index-DHRyopyS.js
```
а на сервере только:
```
/assets/index-ABCD1234.js
```
то загрузите новый билд (или перезалейте папку `dist` целиком).

## Решение

### Пересоберите и перезалейте билд

```bash
npm run build
```

Затем загрузите **всю** папку `dist` на сервер, заменив старую.

### Настройте сервер для SPA

**Nginx:**
```nginx
server {
    listen 80;
    server_name erumarket.ru;
    root /var/www/erumarket.ru;
    index index.html;

    location / {
        try_files $uri $uri/ /index.html;
    }

    location /assets/ {
        expires 1y;
        add_header Cache-Control "public, immutable";
    }
}
```

**Apache (.htaccess):**
```apache
RewriteEngine On
RewriteBase /
RewriteRule ^index\.html$ - [L]
RewriteCond %{REQUEST_FILENAME} !-f
RewriteCond %{REQUEST_FILENAME} !-d
RewriteRule . /index.html [L]
```

### Проверьте настройку base для Vite

В `vite.config.ts` должна быть правильная база:

```ts
export default {
  base: '/',
  build: {
    outDir: 'dist',
    assetsDir: 'assets'
  }
}
```

Если размещаете проект в подкаталоге, меняйте `base` на нужный путь.

### Очистите кэш и пересоберите зависимости

```bash
rm -rf node_modules
rm package-lock.json  # или yarn.lock
npm cache clean --force
npm install
npm run build
```

### Проверка после исправления

1. Откройте сайт в режиме инкогнито
2. Проверьте Network таб - все запросы к `/assets/*` должны быть **200**
3. Убедитесь, что `index.html` и файлы из `dist/assets` синхронны
