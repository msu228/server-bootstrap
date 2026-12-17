# server-bootstrap

Автоматическая подготовка Debian и Ubuntu через Ansible: Caddy, 3x-ui, UwURay, UFW, BBR и безопасная смена SSH-порта.

[English documentation](README.md)

## Запуск

Нужны Ansible Core, OpenSSH, доступ root по ключу и SSH-алиас в `~/.ssh/config`. Проверены Debian 13 и Ubuntu 26.04; для UwURay нужна архитектура x86-64.

```sh
git clone https://github.com/msu228/server-bootstrap.git
cd server-bootstrap
ansible-playbook -i 'myserver,' bootstrap.yml --syntax-check
ansible-playbook -i 'myserver,' bootstrap.yml -e audit_only=true
ansible-playbook -i 'myserver,' bootstrap.yml -e domain=example.com -e ssh_port=6284 -e show_panel_credentials=false
```

Перед установкой проверь ключ хоста, сделай резервную копию и обеспечь доступ к консоли хостинга. Для HTTPS настрой DNS и разреши веб-порты у провайдера.

Без `ssh_port` текущий порт сохраняется. После миграции обнови SSH-алиас. Без `domain` плейбук спросит домен; `domain=''` сохраняет Caddyfile.

## Настройки

Все значения находятся в `defaults.yml` и переопределяются через `-e`. По умолчанию включены обновление пакетов, UFW, BBR/fq, UwURay и таймер обновления каждые три дня. Перезагрузка выключена. Панель при новой установке использует SQLite, HTTP на 127.0.0.1:20655 и отключённый сервер подписок.

Дополнительные порты: `ufw_extra_ports`, `ufw_extra_tcp_ports`, `ufw_extra_udp_ports`. Общие правила разрешают TCP и UDP. `http3_enabled` управляет правилом файрвола.

Учётные данные по умолчанию сохраняются в `~/.config/server-bootstrap/credentials` и выводятся на экран. Они могут устареть после ручной смены пароля. Для отключения обоих действий используй `-e show_panel_credentials=false -e save_panel_credentials=false`. Не публикуй секреты и необработанные логи.

## Caddy

Шаблон `Caddyfile.j2` содержит маршруты XHTTP (8001), gRPC (8002), панели и сайта-заглушки. Inbound в Xray необходимо создать самостоятельно. Пользовательские конфиги сохраняются, если не задано принудительное перезаписывание:

```sh
ansible-playbook -i 'myserver,' bootstrap.yml -e domain=example.com -e force_caddyfile=true -e show_panel_credentials=false
```

Команда заменяет весь Caddyfile. Перед заменой выполняется валидация, при ошибке reload предусмотрено восстановление резервной копии. Пустой домен сохраняет конфиг даже при force.

## Ограничения

Один сервер за запуск. `audit_only=true` — диагностика без установки (Python должен быть установлен); check mode не поддерживается. На существующем сервере обновление пакетов и UwURay может перезапустить службы. Проверь необходимые порты перед включением UFW. При миграции удаляются общие разрешающие правила старого SSH-порта; нестандартные правила проверь отдельно. Настройки аутентификации не меняются.

Ubuntu 24.04, реальный аварийный откат SSH, отдельный сценарий распознавания штатного Caddyfile и передача трафика через XHTTP/gRPC пока не проверены. Установщики и релизы загружаются динамически; проверяй их перед использованием в production.

## Лицензия

GPL-3.0-only, полный текст в [LICENSE](LICENSE). Устанавливаемые сторонние программы сохраняют собственные лицензии.
