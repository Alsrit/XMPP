# Стек XMPP-сервера

Этот репозиторий содержит простую конфигурацию Docker, включающую:

- **Prosody** — XMPP-сервер
- **Coturn** — сервер TURN/STUN
- **Nginx** — выдаёт веб-клиент и проксирует BOSH/WebSocket
- **Converse.js** — XMPP-клиент в браузере (интерфейс по умолчанию на русском), подключается из CDN

## Использование

1. Установите Docker и Docker Compose.
2. Запустите сервисы (образ Prosody будет собран с модулями `turncredentials` и `admin_web`):
   ```bash
   docker compose up -d
   ```
3. Создайте администратора XMPP (внутри контейнера `prosody`):
   ```bash
   docker compose exec prosody prosodyctl register admin localhost password
   ```
4. Откройте <http://localhost> в браузере и войдите через русифицированный интерфейс Converse.js.
5. Админ-панель Prosody доступна по адресу <http://localhost:5280/admin>; войдите пользователем `admin@localhost`.

Общая секретная фраза `changeme` используется для авторизации Prosody ↔ Coturn; замените её в продакшене.
