# Установка сервера для веб

Инструкция (делайте шаги по порядку и все запустится):

## 1) Что должно быть установлено

- Docker Desktop (или Docker Engine + Compose v2).
- Git (желательно, но не обязательно, если папку уже дали архивом).

**Склонируйте себе репозиторий или скачайте архивом** 
```
git clone https://github.com/Lifestealer86/webserver
```

## 2) Подготовьте `.env`

Находитесь в папке проекта.

Скопируйте файл:

- Windows (PowerShell):
  ```powershell
  copy .env.example .env
  ```
- Linux:
  ```bash
  cp .env.example .env
  ```

Откройте `.env` и поменяйте обязательно:

- `ADMIN_PASSWORD`
- `USER_PASSWORD`
- `ENCRYPTION_KEY` (ровно 32 символа)
- `JWT_TOKEN`
- `SERVER_NAME` (ваш домен, например `websrv.local`)
- `PARTICIPANT_FILE_ACCESS_HOST` (реальный IP этого сервера в сети)

Проверьте, что стоит:

```env
WEBSRV_IMAGE_PREFIX=ghcr.io/lifestealer86/websrv
WEBSRV_VERSION=1.0.0
PARTICIPANT_IMAGES_ENABLED=1
WEBSRV_REBUILD_PARTICIPANT_IMAGES=0 # нужен при обновлении версий сборок
```

## 3) Скачайте образы

- Windows:
  ```powershell
  .\pull-images.ps1
  ```
- Linux:
  ```bash
  chmod +x pull-images.sh # даём права на исполнение скрипта
  ./pull-images.sh
  ```

## 4) Запустите сервисы

```bash
docker-compose up -d
```

## 5) Проверьте, что все работает

```bash
docker-compose ps
```

Должны быть `Up`: `server`, `mysqldb`, `pma`, `websrv-dns` (и `gitea`, если включен).

## 6) DNS для поддоменов (без настройки каждого имени у сисадмина)

Сервис **`websrv-dns`** (dnsmasq) читает из `.env`:

- `SERVER_NAME` — зона (например `websrv.local`);
- `PARTICIPANT_FILE_ACCESS_HOST` — IP, на который указывают **все** имена этой зоны.

То есть одна запись по сути:

```text
websrv.local      -> 192.168.x.x
*.websrv.local    -> 192.168.x.x
```

Дальше **nginx** в контейнере `server` разводит по заголовку `Host`: `pma.`, `gitea.`, `login-m1.` и т.д.

**Сисадмину** достаточно одного из вариантов:

1. Условный форвард зоны `SERVER_NAME` на IP сервера, порт **53**; или  
2. Выдать клиентам DNS = IP сервера (остальные запросы уйдут на `WEBSRV_DNS_UPSTREAM`, по умолчанию `8.8.8.8`).

Проверка с любого ПК в сети:

```bash
nslookup pma.websrv.local 192.168.x.x
```

(`192.168.x.x` — IP сервера с dnsmasq)

Отключить внутренний DNS: `WEBSRV_DNS_ENABLED=0` в `.env`.

## 7) Откройте в браузере

- Личные кабинеты: `http://<SERVER_NAME>/`
- phpMyAdmin: `http://pma.<SERVER_NAME>/`
- Gitea: `http://gitea.<SERVER_NAME>/` (если `GITEA_ENABLED=1`)

Без DNS на клиентах можно временно добавить в `hosts` одну строку (неудобно для многих участников) — лучше включить `websrv-dns` как выше.

---

## Обновление до новой версии

1. В `.env` поменяйте `WEBSRV_VERSION` (например `1.0.1`).
2. Выполните:

- Windows:
  ```powershell
  .\pull-images.ps1
  docker compose up -d
  ```
- Linux:
  ```bash
  ./pull-images.sh
  docker compose up -d
  ```

---

## Для работы конкурсанта

- Все данные в личном кабинете (включая ссылки и команды). На Windows лучше использовать [WSL](https://learn.microsoft.com/windows/wsl/install).
- При каждом запуске/пересборке контейнера генерируется порт для подключений

## Если что-то не запускается

Проверьте статус:

```bash
docker-compose ps
```

Посмотрите логи сервера:

```bash
docker-compose logs -n 200 server
```

Частые причины поломки:

- Docker не запущен | не установлен. (systemctl start docker / systemctl enable docker).
- Неправильный `SERVER_NAME` или нет DNS/hosts.
- Неправильный `ENCRYPTION_KEY` (не 32 символа).
- Не скачаны образы (`pull-images` не запускали).
- Занят порт 80 (`SERVER_PORT`).
