# Руководство по развёртыванию Openfire XMPP-сервера с голосовым чатом

## 1. Обзор решения
Решение основано на следующих компонентах:

- **Openfire** — XMPP-сервер с веб-панелью администрирования.
- **Openfire Meetings** — плагин, добавляющий веб-клиент и голосовые/видео-конференции (WebRTC на базе Jitsi).
- **Nginx Proxy Manager (NPM)** — выполняет роль реверс-прокси, выпускает и продлевает TLS-сертификаты Let's Encrypt, публикует веб-интерфейсы.
- **Converse/OfMeet** — веб-интерфейс для текстовых и голосовых комнат (поставляется вместе с плагином Meetings).

Архитектура: внешние пользователи работают с доменами `xmpp.example.com`, `meet.example.com` и `admin.example.com`, которые указывают на публичный IP сервера NPM. NPM проксирует HTTP(S)-трафик к Openfire, а клиенты XMPP подключаются напрямую к портам Openfire (5222/5269). Все компоненты устанавливаются напрямую в систему без Docker.

## 2. Предварительные требования

1. **ОС**: Debian 12 (Bookworm) или Ubuntu Server 22.04/24.04 LTS (x86_64).
2. **Доступ**: SSH с правами `sudo` или root.
3. **DNS**: A/AAAA записи для доменов:
   - `xmpp.example.com` — клиентские подключения XMPP и BOSH/WebSocket;
   - `meet.example.com` — веб-конференции;
   - `admin.example.com` — панель администрирования.
4. **Порты** (открыть на фаерволе и пробросить с внешнего периметра):
   - TCP 5222 (клиент XMPP), 5269 (federation, опционально), 5275 (external components, опционально), 7070/7443 (BOSH/HTTPS), 9090/9091 (админка, будет спрятана за NPM), 3478/5349 (если понадобится TURN-сервер).
5. **Nginx Proxy Manager** установлен на том же сервере или в той же сети, чтобы проксировать трафик к Openfire.

## 3. Подготовка системы

```bash
sudo apt update && sudo apt upgrade -y
# На Debian 12 дополнительно установите базовые утилиты, если они ещё не стоят:
sudo apt install -y curl ca-certificates gnupg
sudo timedatectl set-timezone Europe/Moscow    # при необходимости укажите свой часовой пояс
```

### 3.1. Базовый фаервол (UFW)

```bash
sudo apt install -y ufw
sudo ufw default deny incoming
sudo ufw default allow outgoing
sudo ufw allow OpenSSH
sudo ufw allow 5222/tcp
sudo ufw allow 5269/tcp
sudo ufw allow 7070/tcp
sudo ufw allow 7443/tcp
sudo ufw allow 9090/tcp
sudo ufw allow 9091/tcp
sudo ufw enable
```

Если NPM расположен на другом сервере, откройте доступ только с его IP-адреса (например, `sudo ufw allow from <IP_NPM> to any port 7443 proto tcp`).

## 4. Установка Openfire

1. Скачайте актуальный `.deb` пакет (проверьте [страницу загрузки](https://www.igniterealtime.org/downloads/)):

   ```bash
   OPENFIRE_VERSION=4.8.3
   wget https://download.igniterealtime.org/openfire/openfire_${OPENFIRE_VERSION}_all.deb
   ```

2. Установите пакет и подтяните зависимости (для Debian apt автоматически установит `default-jre-headless`):

   ```bash
   sudo apt install -y ./openfire_${OPENFIRE_VERSION}_all.deb
   ```

   Пакет создаст пользователя `openfire`, установит файлы в `/opt/openfire` и пропишет systemd-сервис.

3. Запустите и активируйте службу:

   ```bash
   sudo systemctl enable --now openfire
   sudo systemctl status openfire
   ```

   Убедитесь, что статус `Active: active (running)`.

## 5. Первичная настройка через мастер

1. Откройте `http://<IP_сервера>:9090` в браузере.
2. Выберите язык интерфейса.
3. Укажите XMPP-домен (обычно `xmpp.example.com`) и имя хоста сервера.
4. Выберите тип базы данных «Встроенная» (Embedded Database) для простой установки.
5. Создайте пароль администратора (`admin@example.com` по умолчанию).
6. После завершения авторизуйтесь в панели (`http://<IP>:9090`).

Чтобы сразу использовать HTTPS, откройте `https://<IP>:9091` — сертификат пока будет самоподписанный.

## 6. Настройка XMPP-служб

В панели администратора выполните:

1. **Server ▸ Server Settings ▸ Client Connections**:
   - Убедитесь, что порты 5222/5223 активны.
   - Включите **StartTLS Required** для порта 5222.
   - Активируйте **WebSocket** и **BOSH (HTTP Bind)**, запомните URL `https://xmpp.example.com/http-bind/` и `wss://xmpp.example.com/xmpp-websocket`.
2. **Server ▸ Server Settings ▸ Media Services** — пока оставить значения по умолчанию, позже добавим TURN при необходимости.
3. **Users/Groups** — создайте учётные записи для тестов (например, `alice` и `bob`).
4. **Group Chat ▸ Service Summary** — создайте сервис комнат, например `conference.xmpp.example.com`.

## 7. Установка плагина Openfire Meetings

1. В админке перейдите в **Plugins ▸ Available Plugins**.
2. Найдите «Openfire Meetings» и нажмите **Install**. По завершении плагин появится в списке установленных.
3. Зайдите в **Meetings ▸ Configuration** и заполните ключевые поля:
   - *Focus XMPP Domain*: `focus.xmpp.example.com` (создаётся автоматически).
   - *Public Web Domain*: `meet.example.com`.
   - *Use secure WebSocket* — включите.
   - Проверьте, что включены **Jitsi Videobridge** и **SIP Gateway** (по желанию).
4. Убедитесь, что сервис доступен локально: `https://<IP>:7443/ofmeet` (сертификат пока самоподписанный).

## 8. Публикация сервисов через Nginx Proxy Manager

### 8.1. Выпуск сертификата Let's Encrypt

1. В интерфейсе NPM откройте раздел **SSL Certificates**.
2. Нажмите **Add SSL Certificate ▸ Let’s Encrypt**.
3. Введите домены: `xmpp.example.com`, `meet.example.com`, `admin.example.com`.
4. Укажите email для уведомлений, согласитесь с условиями, включите **Use DNS Challenge** если требуется wildcard. После выдачи сертификат появится в списке.

### 8.2. Настройка Proxy Hosts

Создайте три прокси с включёнными опциями **Force SSL**, **HTTP/2**, **Websockets Support** и выбранным сертификатом.

| Домен | Internal Scheme | Forward Hostname/IP | Forward Port | Дополнительные настройки |
|-------|-----------------|---------------------|--------------|--------------------------|
| `admin.example.com` | `https` | `IP_сервера_Openfire` | `9091` | (опционально) Access List, Basic Auth |
| `xmpp.example.com` | `https` | `IP_сервера_Openfire` | `7443` | Добавьте **Custom Location** `/xmpp-websocket` и `/http-bind` на тот же порт |
| `meet.example.com` | `https` | `IP_сервера_Openfire` | `7443` | Путь `/ofmeet` уже доступен через этот хост |

После применения проверьте доступность:

- `https://admin.example.com` — панель администрирования (работает через NPM, сертификат валиден).
- `https://xmpp.example.com/http-bind/` — должен отвечать кодом `200` (или `404` без запроса, что тоже признак работы сервиса).
- `https://meet.example.com/ofmeet/` — веб-интерфейс конференций.

> **Важно.** Порты 5222/5269 не могут быть проксированы через NPM, поэтому обеспечьте прямую маршрутизацию или проброс портов с внешнего роутера на сервер Openfire. Сертификаты для этих портов импортируем на следующем шаге.

## 9. Импорт сертификатов Let's Encrypt в Openfire (для XMPP-портов)

1. В интерфейсе NPM откройте созданный сертификат и нажмите **Download** — вы получите архив с файлами `fullchain.pem` и `privkey.pem`.
2. Скопируйте файлы на сервер Openfire (пример для NPM, работающего в Docker на том же хосте):

   ```bash
   sudo mkdir -p /opt/openfire/certs/npm
   sudo cp /opt/nginx-proxy-manager/data/letsencrypt/archive/npm-XXXX/fullchain.pem /opt/openfire/certs/npm/
   sudo cp /opt/nginx-proxy-manager/data/letsencrypt/archive/npm-XXXX/privkey.pem /opt/openfire/certs/npm/
   sudo chown -R openfire:openfire /opt/openfire/certs/npm
   ```

   Если NPM на другом сервере — используйте `scp`.

3. Преобразуйте сертификат в формат PKCS#12:

   ```bash
   sudo -u openfire openssl pkcs12 -export \
     -in /opt/openfire/certs/npm/fullchain.pem \
     -inkey /opt/openfire/certs/npm/privkey.pem \
     -name xmpp-letsencrypt \
     -out /opt/openfire/certs/npm/xmpp.p12
   ```

   При появлении запроса задайте пароль (запомните его).

4. Импортируйте сертификат в хранилище Openfire:

   ```bash
   sudo keytool -importkeystore \
     -deststorepass changeit \
     -destkeypass changeit \
     -destkeystore /opt/openfire/resources/security/keystore \
     -srckeystore /opt/openfire/certs/npm/xmpp.p12 \
     -srcstoretype PKCS12 \
     -srcstorepass <пароль_из_шага_3> \
     -alias xmpp-letsencrypt
   ```

5. Повторите импорт в truststore (для входящих соединений):

   ```bash
   sudo keytool -importkeystore \
     -deststorepass changeit \
     -destkeypass changeit \
     -destkeystore /opt/openfire/resources/security/truststore \
     -srckeystore /opt/openfire/certs/npm/xmpp.p12 \
     -srcstoretype PKCS12 \
     -srcstorepass <пароль_из_шага_3> \
     -alias xmpp-letsencrypt
   ```

6. Перезапустите сервис:

   ```bash
   sudo systemctl restart openfire
   ```

7. В панели администратора откройте **Server ▸ Certificates** и убедитесь, что новый сертификат назначен для `Client` и `Server` соединений. Теперь клиенты смогут устанавливать защищённые соединения на 5222/5269 без предупреждений.

## 10. Настройка клиентов и тестирование звонка

1. Установите любое XMPP-приложение (Dino, Gajim, Conversations). Подключите пользователя `alice@xmpp.example.com`.
2. Для мобильных пользователей укажите домен `xmpp.example.com`, порт 5222, включите `StartTLS`.
3. Для браузера откройте `https://meet.example.com/ofmeet/`. Авторизуйтесь как XMPP-пользователь и создайте комнату.
4. Пригласите второго пользователя (`bob`). Проверьте текстовый чат и голосовой вызов. Браузер попросит доступ к микрофону/камере, после подтверждения соединение должно установиться.
5. Убедитесь, что медиапоток идёт напрямую. Если за NAT, добавьте TURN-сервер (см. раздел ниже).

## 11. (Опционально) Добавление TURN-сервера для NAT

Для связи через NAT установите `coturn`:

```bash
sudo apt install -y coturn
sudo sed -i 's/#TURNSERVER_ENABLED=1/TURNSERVER_ENABLED=1/' /etc/default/coturn
```

Добавьте в `/etc/turnserver.conf` строки:

```
listening-port=3478
tls-listening-port=5349
realm=xmpp.example.com
fingerprint
lt-cred-mech
user=turnuser:turnpassword
total-quota=100
bps-capacity=0
no-stun
```

Запустите сервис и добавьте в Openfire: **Meetings ▸ Configuration ▸ External Services** — укажите `turn:xmpp.example.com:3478`, имя пользователя и пароль.

## 12. Резервное копирование

- База данных (Embedded) хранится в `/opt/openfire/data/`. Достаточно остановить сервис и скопировать каталог.
- Конфигурация — файл `/opt/openfire/conf/openfire.xml`.
- Пользовательские загрузки и логи — в `/var/lib/openfire` и `/var/log/openfire`.

Регулярно копируйте эти каталоги перед обновлениями.

## 13. Обновление Openfire

1. Скачайте новую версию `.deb`.
2. Выполните `sudo systemctl stop openfire`.
3. Установите пакет `sudo apt install ./openfire_<version>_all.deb`.
4. Запустите сервис `sudo systemctl start openfire`.
5. Проверьте плагины в админке (возможно, потребуется обновить Openfire Meetings).

## 14. Удаление и очистка

Для полного удаления воспользуйтесь скриптом [`scripts/uninstall_openfire.sh`](../scripts/uninstall_openfire.sh) или выполните команды вручную:

```bash
sudo systemctl stop openfire
sudo apt purge -y openfire
sudo rm -rf /opt/openfire /var/lib/openfire /var/log/openfire /etc/openfire
sudo userdel -r openfire
```

После удаления стоит очистить соответствующие записи в Nginx Proxy Manager и DNS.

## 15. Устранение неполадок

- Проверьте статус `sudo systemctl status openfire` и логи `/var/log/openfire/`.
- Убедитесь, что DNS-записи указывают на правильный IP и что сертификат в NPM выпущен для тех же доменов.
- Для проверки доступности порта используйте `nc -zv xmpp.example.com 5222`.
- Если веб-сокеты не работают, включите **Websocket Support** в NPM и проверьте, что `Origin` совпадает с доменом.
- Для анализа WebRTC откройте `chrome://webrtc-internals` в браузере.

## 16. Что дальше

- Настройте федерацию XMPP с другими серверами (включите порт 5269).
- Подключите внешние компоненты (например, Matterbridge) через порт 5275.
- Добавьте аутентификацию по LDAP, если требуется единый каталог пользователей.

Следуя этому руководству, вы получаете полнофункциональный XMPP-сервер с голосовой и веб-коммуникацией, управляемый через удобную панель и защищённый сертификатами Let's Encrypt.
