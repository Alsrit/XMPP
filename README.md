# Стек XMPP-сервера

Этот репозиторий содержит простую конфигурацию Docker, включающую:

- **Prosody** — XMPP-сервер
- **Coturn** — сервер TURN/STUN
- **Nginx** — отдаёт начальную страницу и проксирует BOSH/WebSocket и админку, открывая порты 80 и 443, обслуживая HTTPS
- **Converse.js** — XMPP‑клиент в браузере, подгружается из публичного CDN

## Использование

1. Установите Docker и Docker Compose.
2. При желании проверьте корректность конфигурации:
   ```bash
   docker compose config
   ```
3. Поместите TLS‑сертификаты `fullchain.pem` и `privkey.pem` в каталог `config/certs/` — они будут смонтированы в контейнер Nginx по пути `/etc/nginx/certs/`.
4. Запустите сервисы (образ Prosody уже содержит модули `turncredentials`, `admin_web` и готовые аккаунты):
   ```bash
   docker compose up -d
   ```
5. Веб‑клиент и админ‑панель доступны по HTTPS на <https://xmpp.cg-formula.ru> и <https://xmpp.cg-formula.ru/admin>. Скрипты Converse.js загружаются из CDN, интерфейс по умолчанию русифицирован. Войдите тестовым пользователем `user@cg-formula.ru` с паролем `userpass` или администратором `admin@cg-formula.ru` / `adminpass`.

Общая секретная фраза `changeme` используется для авторизации Prosody ↔ Coturn, а стандартные пароли `adminpass`/`userpass` предназначены только для тестов — замените их перед боевым использованием.
