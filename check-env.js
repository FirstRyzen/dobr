/**
 * Скрипт для проверки настроек окружения
 * Запуск: node check-env.js
 */

import { readFileSync } from 'fs';
import { join, dirname } from 'path';
import { fileURLToPath } from 'url';

const __filename = fileURLToPath(import.meta.url);
const __dirname = dirname(__filename);

console.log('🔍 Проверка настроек окружения...\n');

// Проверяем наличие .env.local
const envPath = join(__dirname, '.env.local');

try {
  const envContent = readFileSync(envPath, 'utf8');
  console.log('✅ Файл .env.local найден\n');
  
  // Парсим переменные
  const envVars = {};
  envContent.split('\n').forEach(line => {
    const trimmed = line.trim();
    if (trimmed && !trimmed.startsWith('#')) {
      const match = trimmed.match(/^([^=:#]+)=(.*)$/);
      if (match) {
        const key = match[1].trim();
        const value = match[2].trim().replace(/^["']|["']$/g, '');
        envVars[key] = value;
      }
    }
  });
  
  // Проверяем обязательные переменные
  const required = [
    'VITE_SUPABASE_URL',
    'VITE_SUPABASE_PUBLISHABLE_KEY'
  ];
  
  let allOk = true;
  
  required.forEach(key => {
    if (!envVars[key]) {
      console.error(`❌ ${key} не найден в .env.local`);
      allOk = false;
    } else {
      const value = envVars[key];
      
      // Проверяем формат URL
      if (key === 'VITE_SUPABASE_URL') {
        if (!value.startsWith('http://') && !value.startsWith('https://')) {
          console.warn(`⚠️  ${key} выглядит некорректно: ${value}`);
          console.warn('   Ожидается URL вида: https://your-project-id.supabase.co');
        } else if (!value.includes('.supabase.co')) {
          console.warn(`⚠️  ${key} может быть некорректным: ${value}`);
        } else {
          console.log(`✅ ${key} настроен: ${value.substring(0, 40)}...`);
        }
      }
      
      // Проверяем формат ключа
      if (key === 'VITE_SUPABASE_PUBLISHABLE_KEY') {
        // Поддерживаем как старый формат (JWT токен ~200+ символов), так и новый (sb_publishable_...)
        if (value.startsWith('sb_publishable_')) {
          console.log(`✅ ${key} настроен (новый формат, ${value.length} символов)`);
        } else if (value.length < 50) {
          console.warn(`⚠️  ${key} выглядит слишком коротким (${value.length} символов)`);
          console.warn('   Проверьте правильность ключа в Supabase Dashboard');
        } else {
          console.log(`✅ ${key} настроен (JWT формат, ${value.length} символов)`);
        }
      }
      
      // Проверяем формат service role key
      if (key === 'VITE_SUPABASE_SERVICE_ROLE_KEY') {
        if (value.startsWith('sb_secret_')) {
          console.log(`✅ ${key} настроен (новый формат, ${value.length} символов)`);
        } else if (value.startsWith('eyJ')) {
          console.log(`✅ ${key} настроен (JWT формат, ${value.length} символов)`);
        } else {
          console.log(`✅ ${key} настроен (${value.length} символов)`);
        }
      }
    }
  });
  
  
  console.log('\n' + '='.repeat(50));
  
  if (allOk) {
    console.log('✅ Все обязательные настройки присутствуют!');
    console.log('\n📝 Следующие шаги:');
    console.log('   1. Убедитесь, что значения правильные (из Supabase Dashboard)');
    console.log('   2. Перезапустите dev сервер: npm run dev');
    console.log('   3. Откройте сайт в браузере и проверьте консоль (F12)');
  } else {
    console.log('❌ Некоторые настройки отсутствуют!');
    console.log('\n📖 См. инструкцию: НАСТРОЙКА_ENV.md');
    process.exit(1);
  }
  
} catch (error) {
  if (error.code === 'ENOENT') {
    console.error('❌ Файл .env.local не найден!\n');
    console.log('📝 Создайте файл .env.local в корне проекта со следующим содержимым:');
    console.log('');
    console.log('VITE_SUPABASE_URL=https://your-project-id.supabase.co');
    console.log('VITE_SUPABASE_PUBLISHABLE_KEY=your_anon_key_here');
    console.log('');
    console.log('📖 Подробная инструкция: НАСТРОЙКА_ENV.md');
    process.exit(1);
  } else {
    console.error('❌ Ошибка при чтении .env.local:', error.message);
    process.exit(1);
  }
}

