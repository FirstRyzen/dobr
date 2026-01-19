# Структура проекта формы создания объявления

## Краткое описание структуры файлов

### 1. Валидация и типы
- `lib/validators/realtyAdSchema.ts` - Zod схемы валидации для всех шагов формы
- Экспортирует типы для каждого шага и полную форму

### 2. Компоненты формы
- `components/form/*` - Базовые компоненты формы (Input, Select, Toggle, CheckboxGroup, Chips, Textarea, MoneyInput, AreaInput, PhoneInput)

### 3. Шаги формы
- `features/realtyAd/steps/StepType.tsx` - Шаг 1: Тип объекта (квартира/дом/коммерческая/земля, продажа/аренда, первичка/вторичка)
- `features/realtyAd/steps/StepAddress.tsx` - Шаг 2: Адрес (город, район, метро, улица, дом, ЖК, застройщик)
- `features/realtyAd/steps/StepParams.tsx` - Шаг 2: Параметры (площади, этаж, комнаты, ремонт, год постройки и т.д.)
- `features/realtyAd/steps/StepDeal.tsx` - Шаг 3: Условия сделки (цена, ипотека, торг для продажи; или условия аренды)
- `features/realtyAd/steps/StepDesc.tsx` - Шаг 4: Описание (заголовок, описание, удобства, правила, особенности)
- `features/realtyAd/steps/StepMedia.tsx` - Шаг 5: Фото и планировка (загрузка фото, планировка, видео)
- `features/realtyAd/steps/StepContacts.tsx` - Шаг 6: Контакты (имя, телефон, способы связи, время звонка)

### 4. Главная страница
- `features/realtyAd/RealtyAdCreatePage.tsx` - Контейнер формы с логикой навигации, валидации, автосохранения

### 5. Вспомогательные компоненты
- `components/sidebar/StickySidebar.tsx` - Боковая панель с прогрессом, списком шагов, кнопками действий
- `components/media/PhotoUploader.tsx` - Компонент загрузки фото с drag&drop, сортировкой, выбором обложки
- `components/preview/PreviewModal.tsx` - Модальное окно предпросмотра объявления

### 6. Утилиты
- `lib/format/money.ts` - Форматирование денежных сумм
- `lib/format/phone.ts` - Форматирование телефонов
- `lib/format/area.ts` - Форматирование площадей
- `lib/utils/scrollToField.ts` - Прокрутка к полю с ошибкой

### 7. Mock данные
- `api/mock/cities.ts` - Список городов
- `api/mock/districts.ts` - Районы по городам
- `api/mock/metro.ts` - Станции метро
- `api/mock/streets.ts` - Улицы
- `api/mock/complexes.ts` - Жилые комплексы
- `api/mock/developers.ts` - Застройщики
- `api/mock/features.ts` - Удобства и особенности

### 8. Стили
- `styles/realtyAd.css` - Все стили для формы

## Как использовать

1. Установите зависимости: `npm install zod react react-dom`
2. Подключите стили: `import './styles/realtyAd.css'`
3. Добавьте роут: `<Route path="/realty/create" element={<RealtyAdCreatePage />} />`
4. Откройте страницу в браузере

## Основные функции

- ✅ 6 шагов формы с валидацией
- ✅ Автосохранение черновика в localStorage (debounce 800мс)
- ✅ Предпросмотр объявления
- ✅ Загрузка фото с drag&drop
- ✅ Визуальный прогресс заполнения
- ✅ Подсветка ошибок и прокрутка к полям
- ✅ Условные поля в зависимости от типа объекта/сделки




