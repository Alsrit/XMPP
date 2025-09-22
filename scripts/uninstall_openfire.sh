#!/usr/bin/env bash
set -euo pipefail

if [[ $EUID -ne 0 ]]; then
  echo "Этот скрипт нужно запускать от root или через sudo." >&2
  exit 1
fi

echo "Скрипт удалит Openfire, его данные и системного пользователя."
read -rp "Продолжить? (y/N) " reply
if [[ ! ${reply} =~ ^[Yy]$ ]]; then
  echo "Отменено пользователем."
  exit 0
fi

systemctl stop openfire 2>/dev/null || true
systemctl disable openfire 2>/dev/null || true

if command -v apt >/dev/null; then
  if apt list --installed 2>/dev/null | grep -q '^openfire/'; then
    DEBIAN_FRONTEND=noninteractive apt purge -y openfire || apt remove -y openfire
  else
    echo "Пакет openfire не найден среди установленных." >&2
  fi
else
  echo "Предупреждение: apt не найден. Удалите пакет вручную, если требуется." >&2
fi

rm -rf /opt/openfire /var/lib/openfire /var/log/openfire /etc/openfire

if id openfire &>/dev/null; then
  userdel -r openfire 2>/dev/null || true
fi
if getent group openfire >/dev/null; then
  groupdel openfire 2>/dev/null || true
fi

systemctl daemon-reload

echo "Openfire и связанные данные удалены."
