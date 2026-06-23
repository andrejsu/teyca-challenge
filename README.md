# ТЕЙКА - тестовое задание

## Стек

- **Ruby / Sinatra** (`Sinatra::Base`) + **Puma**
- **Sequel** поверх **SQLite** (`test.db`)
- **Alba** - сериализация JSON
- **RSpec** - тесты


## Запуск

```bash
bundle install
bundle exec rackup            # http://localhost:9292
```

Конфигурация через `.env` / `.env.<RACK_ENV>`
По умолчанию используется `test.db` в корне.

## API

Оба эндпоинта принимают и возвращают JSON.

### `POST /operation` - расчёт скидки

Считает скидки, кэшбэк и доступную сумму к списанию по позициям корзины,
создаёт операцию (`done: false`).

```json
{ "user_id": 1, "positions": [{ "id": 3, "price": 40, "quantity": 1 }] }
```

### `POST /submit` - подтверждение

Применяет списание бонусов к ранее рассчитанной операции, пересчитывает кэшбэк
пропорционально остатку оплачиваемой базы и фиксирует операцию (`done: true`).

```json
{ "user": { "id": 1 }, "operation_id": 1, "write_off": 150 }
```

## Доменные правила

Уровень лояльности пользователя задаётся шаблоном (`templates`):

| Уровень | discount | cashback |
| ------- | -------- | -------- |
| Bronze  | 0 %      | 5 %      |
| Silver  | 5 %      | 5 %      |
| Gold    | 15 %     | 0 %      |

Товары (`products`) могут иметь модификатор поверх уровня:

- `discount` - дополнительная скидка;
- `increased_cashback` - повышенный кэшбэк;
- `noloyalty` - товар вне программы (нет скидки/кэшбэка, нельзя списывать баллы).

Товара нет в `products` → действуют только правила уровня лояльности.
Проценты хранятся и считаются **в процентных пунктах** (`5`, `15` → делятся на 100).

## Структура

```
config/        application.rb (загрузка), database.rb (Sequel/SQLite)
app/
  routes/      Sinatra-эндпоинты (/operation, /submit)
  services/    CalculateOperation, ConfirmOperation - бизнес-логика
  models/      Sequel-модели + CheckItem (расчёт по позиции)
  serializers/ Alba-сериализаторы ответа
  validators/  валидация входящих запросов
  middleware/  ErrorHandler - маппинг ошибок в HTTP-ответы
lib/           errors.rb (классы ошибок), coerce.rb (BigDecimal → Integer/Float)
spec/          RSpec-тесты и фабрики
```
