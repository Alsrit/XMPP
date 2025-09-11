# Стек XMPP-сервера

Этот репозиторий содержит простую конфигурацию Docker, включающую:

- **Prosody** — XMPP-сервер
- **Coturn** — сервер TURN/STUN
- **Nginx** — выдаёт веб-клиент и проксирует BOSH/WebSocket и админку
- **Converse.js** — XMPP-клиент в браузере (интерфейс по умолчанию на русском)

## Использование

1. Установите Docker и Docker Compose.
2. При желании проверьте корректность конфигурации:
   ```bash
   docker compose config
   ```
3. Запустите сервисы (образ Prosody уже содержит модули `turncredentials`, `admin_web` и готовые аккаунты):
   ```bash
   docker compose up -d
   ```
4. Веб‑клиент доступен на <http://localhost>. Войдите тестовым пользователем `user@localhost` с паролем `userpass`.
5. Админ‑панель Prosody проксируется по адресу <http://localhost/admin>. Для входа используйте `admin@localhost` / `adminpass`.

Общая секретная фраза `changeme` используется для авторизации Prosody ↔ Coturn, а стандартные пароли `adminpass`/`userpass` предназначены только для тестов — замените их перед боевым использованием.
