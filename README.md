# Стек XMPP-сервера

Этот репозиторий содержит простую конфигурацию Docker, включающую:

- **Prosody** — XMPP-сервер
- **Coturn** — сервер TURN/STUN
- **Nginx** — отдаёт начальную страницу и проксирует BOSH/WebSocket и админку
- **Converse.js** — XMPP‑клиент в браузере, подгружается из публичного CDN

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
4. Веб‑клиент доступен на <https://xmpp.cg-formula.ru>. Скрипты Converse.js загружаются из CDN, интерфейс по умолчанию русифицирован. Войдите тестовым пользователем `user@cg-formula.ru` с паролем `userpass`.
5. Админ‑панель Prosody доступна на <https://xmpp.cg-formula.ru/admin>. Для входа используйте `admin@cg-formula.ru` / `adminpass`.

   > Для работы по HTTPS и выдачи TURN-учётных данных создайте DNS-записи `A cg-formula.ru`, `A xmpp.cg-formula.ru` и `A turn.cg-formula.ru`. Позаботьтесь, чтобы на хосте в каталоге `/etc/nginx/certs/` лежали файлы `fullchain.pem` и `privkey.pem` (например, их может выпустить Nginx Proxy Manager); Docker Compose подключает этот каталог к контейнеру Nginx автоматически.

Общая секретная фраза `changeme` используется для авторизации Prosody ↔ Coturn, а стандартные пароли `adminpass`/`userpass` предназначены только для тестов — замените их перед боевым использованием.
