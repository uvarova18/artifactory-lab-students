# Лабораторная работа: JFrog Artifactory

<details>
  <summary>Текст задания</summary>


**Что делаем:** поднимаем свой менеджер артефактов и учимся работать
с ним из командной строки: публиковать, скачивать, проверять,
автоматизировать.

## Как работать

1. Задания лежат в папках `task01-...` … `task15-...`.
   Выполняйте **по порядку** — каждое опирается на предыдущее.
2. В каждой папке свой `README.md` с подробными шагами. Команды даны
   целиком; иногда есть пропуск `____` или пометка **ВПИШИТЕ** — туда
   подставьте своё значение (пароль, версию, одно слово).
3. `pro01`…`pro10` — задания повышенной сложности для тех, кто закончил
   базу. Там скрипты дописываются самостоятельнее.
4. По каждому заданию в конце написано, что сдать в отчёт
   (скриншот или вывод команды).

## Подготовка

```bash
git clone <ссылка-на-репозиторий>
cd artifactory-lab-students
```

Дальше — в `task01-run/README.md`.

## Карта заданий

**Базовый уровень**

| Папка | Тема |
|---|---|
| `task01-run` | Запуск стенда |
| `task02-health` | Проверка готовности |
| `task03-login` | Вход в интерфейс, смена пароля |
| `task04-repo-ui` | Создание репозитория в интерфейсе |
| `task05-repo-api` | Список репозиториев через API |
| `task06-build-app` | Приложение и архив |
| `task07-upload` | Публикация артефакта |
| `task08-ui-artifact` | Артефакт в интерфейсе |
| `task09-download` | Скачивание |
| `task10-verify` | Проверка целостности (sha256) |
| `task11-new-version` | Выпуск версии 1.0.1 |
| `task12-file-info` | Паспорт артефакта через API |
| `task13-pipe` | Конвейер: достаём sha256 |
| `task14-checksum` | Загрузка с проверкой суммы |
| `task15-aql` | Поиск по хранилищу (AQL) |

**Про-уровень**

| Папка | Тема |
|---|---|
| `pro01-cleanup` | Retention: чистка старых версий |
| `pro02-publish` | Полноценный скрипт публикации |
| `pro03-deploy` | Скрипт деплоя последней версии |
| `pro04-permissions` | Права доступа |
| `pro05-secrets` | Пароли вне кода (env, .netrc) |
| `pro06-remote` | Remote-репозиторий и кэш |
| `pro07-virtual` | Virtual-репозиторий |
| `pro08-promotion` | Promotion: из dev в прод |
| `pro09-pipeline` | Мини-CI/CD: publish + deploy |
| `pro10-ci` | GitHub Actions |

## Оценка

дз1 

1 задача - 1 балла

2 задачи - 2 балла

3 - 3

4 - 4

5 - 5

6 - 6

7 - 6

8 - 7

9 - 7

10 - 8

11 - 8

12 - 9

13 - 9

14 - 10

15 - 10

дз2


1 задача - 2 балла

2 задачи - 4 балла

3 - 5

4 - 6

5 - 7

6 - 8

7 - 8

8 - 9

9 - 9

10 - 10


## Если что-то не работает

- Стенд долго стартует — нормально до 3–7 минут: `docker compose logs -f`.
- UI не открывается, хотя API жив — проверьте, что в `docker-compose.yml`
  есть строка `JF_JFCONNECT_ENABLED: "false"` (сервис JFConnect в некоторых
  окружениях ломает загрузку интерфейса).
- `401 Unauthorized` — не тот пароль (нужен заданный при первом входе).
- `400 ... Artifactory Pro` — функция только в платной версии, нормально.
- Начать заново: `docker compose down -v && docker compose up -d`.

</details>

<details>
  <summary>ДЗ 1</summary>


## Задание 1
Проверям, что контейнеры запущены.


`docker compose ps`

```
irinauvarova@Mac artifactory-lab-students % docker compose ps
NAME                   IMAGE                                                   COMMAND                  SERVICE       CREATED          STATUS                    PORTS
artifactory            releases-docker.jfrog.io/jfrog/artifactory-oss:latest   "/usr/local/bin/fips…"   artifactory   12 minutes ago   Up 12 minutes (healthy)   0.0.0.0:8081-8082->8081-8082/tcp, [::]:8081-8082->8081-8082/tcp
artifactory-postgres   postgres:16-alpine                                      "docker-entrypoint.s…"   postgres      12 minutes ago   Up 12 minutes (healthy)   5432/tcp 
```

## Задание 2
Ожидание готовности запуска Artifactory, проверка через health-endpoint.

```
irinauvarova@Mac artifactory-lab-students % curl -o /dev/null -w "%{http_code}\n" http://localhost:8082/ui/
  % Total    % Received % Xferd  Average Speed  Time    Time    Time   Current
                                 Dload  Upload  Total   Spent   Left   Speed
100  24853   0  24853   0      0 686.0k      0                              0
200
```

## Задание 3

![Скриншот](images/task_3.png)

## Задание 4

![Скриншот](images/task_4.png)

## Задание 5
Список репозиториев через командную строку.

```
(base) irinauvarova@Mac artifactory-lab-students % curl -u admin: мой пароль http://localhost:8081/artifactory/api/repositories 
[ {
  "key" : "example-repo-local",
  "description" : "Example artifactory repository",
  "type" : "LOCAL",
  "url" : "http://localhost:8081/artifactory/example-repo-local",
  "packageType" : "Generic"
}, {
  "key" : "myapp-local",
  "description" : "",
  "type" : "LOCAL",
  "url" : "http://localhost:8081/artifactory/myapp-local",
  "packageType" : "Generic"
} ]%                    
```

## Задание 6

Собираем приложение и архив. 

```
(base) irinauvarova@Mac task06-build-app % ls -la myapp-1.0.0.tar.gz
-rw-r--r--  1 irinauvarova  staff  213 21 дек.  14:39 myapp-1.0.0.tar.gz
(base) irinauvarova@Mac task06-build-app % tar -tzf myapp-1.0.0.tar.gz
./
./VERSION
./main.py
```

## Задание 7

```
(base) irinauvarova@Mac task07-upload % chmod +x upload.sh
./upload.sh
{
  "repo" : "myapp-local",
  "path" : "/myapp/1.0.0/myapp-1.0.0.tar.gz",
  "created" : "2026-12-21T11:49:28.185Z",
  "createdBy" : "admin",
  "downloadUri" : "http://localhost:8081/artifactory/myapp-local/myapp/1.0.0/myapp-1.0.0.tar.gz",
  "mimeType" : "application/x-gzip",
  "size" : "213",
  "checksums" : {
    "sha1" : "5c8c05daa3732080121f236f883cc7c8154303c3",
    "md5" : "43d953f085b5fd1423d52a4e4121672f",
    "sha256" : "94cca9613714de5cd77896b8eb858e53aaf538bc57475feb060bfdc73e1dc0d3"
  },
  "originalChecksums" : {
    "sha256" : "94cca9613714de5cd77896b8eb858e53aaf538bc57475feb060bfdc73e1dc0d3"
  },
  "uri" : "http://localhost:8081/artifactory/myapp-local/myapp/1.0.0/myapp-1.0.0.tar.gz"
}
```

## Задание 8
Смотрим на опубликованный файл в интерфейсе. 

![Скриншот](images/task_8.png)

## Задание 9

Скачиваем файл обратно из репозитория.

```
(base) irinauvarova@Mac task09-download % ls -la myapp-1.0.0.tar.gz
-rw-r--r--  1 irinauvarova  staff  213 21 дек.  14:59 myapp-1.0.0.tar.gz
```

## Задание 10
Сравниваем, что файлы одинаковые. 

```
 \
  http://localhost:8081/artifactory/api/storage/myapp-local/myapp/1.0.0/myapp-1.0.0.tar.gz \
  | grep sha256
    "sha256" : "94cca9613714de5cd77896b8eb858e53aaf538bc57475feb060bfdc73e1dc0d3"
    "sha256" : "94cca9613714de5cd77896b8eb858e53aaf538bc57475feb060bfdc73e1dc0d3"
```

## Задание 11

Добавляем новую версию и проверяем её наличие в интерфейсе.

![Скриншот](images/task_11.png)


## Задание 12

Запрашиваем паспорт артефакта. 

```
irinauvarova@Mac task12-file-info % curl -s -u admin:____ \
  http://localhost:8081/artifactory/api/storage/myapp-local/myapp/1.0.0/myapp-1.0.0.tar.gz
{
  "repo" : "myapp-local",
  "path" : "/myapp/1.0.0/myapp-1.0.0.tar.gz",
  "created" : "2026-12-21T11:49:28.185Z",
  "createdBy" : "admin",
  "lastModified" : "2026-12-21T11:49:28.185Z",
  "modifiedBy" : "admin",
  "lastUpdated" : "2026-12-21T11:49:28.436Z",
  "downloadUri" : "http://localhost:8081/artifactory/myapp-local/myapp/1.0.0/myapp-1.0.0.tar.gz",
  "mimeType" : "application/x-gzip",
  "size" : "213",
  "checksums" : {
    "sha1" : "5c8c05daa3732080121f236f883cc7c8154303c3",
    "md5" : "43d953f085b5fd1423d52a4e4121672f",
    "sha256" : "94cca9613714de5cd77896b8eb858e53aaf538bc57475feb060bfdc73e1dc0d3"
  },
  "originalChecksums" : {
    "sha256" : "94cca9613714de5cd77896b8eb858e53aaf538bc57475feb060bfdc73e1dc0d3"
  },
  "uri" : "http://localhost:8081/artifactory/api/storage/myapp-local/myapp/1.0.0/myapp-1.0.0.tar.gz"
}
```

## Задание 13

```
(base) irinauvarova@Mac task13-pipe % chmod +x info.sh
./info.sh
94cca9613714de5cd77896b8eb858e53aaf538bc57475feb060bfdc73e1dc0d3
```

## Задание 14

Проверка файла во время загрузки.

```
irinauvarova@Mac task14-checksum % chmod +x checked-upload.sh                                          
./checked-upload.sh
{
  "repo" : "myapp-local",
  "path" : "/myapp/1.0.1-checked/myapp-1.0.1.tar.gz",
  "created" : "2026-12-21T13:04:57.915Z",
  "createdBy" : "admin",
  "downloadUri" : "http://localhost:8081/artifactory/myapp-local/myapp/1.0.1-checked/myapp-1.0.1.tar.gz",
  "mimeType" : "application/x-gzip",
  "size" : "218",
  "checksums" : {
    "sha1" : "ccc8db0d83b76fc2e951ede2d78fd0260cb1692a",
    "md5" : "8d25c24fc05749c4c3165e8c8e722f5e",
    "sha256" : "1f05721822e3b599974d145dbdb67f3858d19265fae738d03a1ba0b94d4fe181"
  },
  "originalChecksums" : {
    "sha256" : "1f05721822e3b599974d145dbdb67f3858d19265fae738d03a1ba0b94d4fe181"
  },
  "uri" : "http://localhost:8081/artifactory/myapp-local/myapp/1.0.1-checked/myapp-1.0.1.tar.gz"
}
HTTP-код: 201
```

```
(base) irinauvarova@Mac task14-checksum % chmod +x checked-upload.sh
./checked-upload.sh
{
  "errors" : [ {
    "status" : 409,
    "message" : "Checksum policy 'LocalRepoChecksumPolicy: CLIENT' rejected the artifact 'myapp-local:myapp/1.0.1-checked/myapp-1.0.1.tar.gz'. Checksums info: ChecksumsInfo{checksums={SHA-1=ChecksumInfo{type=SHA-1, original='null', actual='ccc8db0d83b76fc2e951ede2d78fd0260cb1692a'}, MD5=ChecksumInfo{type=MD5, original='null', actual='8d25c24fc05749c4c3165e8c8e722f5e'}, SHA-256=ChecksumInfo{type=SHA-256, original='0000', actual='1f05721822e3b599974d145dbdb67f3858d19265fae738d03a1ba0b94d4fe181'}}}"
  } ]
}
HTTP-код: 409
```

```
irinauvarova@Mac task14-checksum % curl -s -u admin:______ \
  http://localhost:8081/artifactory/api/storage/myapp-local/myapp/1.0.1-checked/myapp-1.0.1.tar.gz \
  | grep sha256 | sort -u
    "sha256" : "1f05721822e3b599974d145dbdb67f3858d19265fae738d03a1ba0b94d4fe181"
```

## Задание 15

Ищем артефакты запросом на языке AQL.

```
(base) irinauvarova@Mac task15-aql % curl -s -u admin:____ -X POST \
  -H "Content-Type: text/plain" \
  -d 'items.find({"repo": "myapp-local", "path": {"$match": "myapp/1.0.0*"}})' \
  http://localhost:8081/artifactory/api/search/aql

{
"results" : [ {
  "repo" : "myapp-local",
  "path" : "myapp/1.0.0",
  "name" : "myapp-1.0.0.tar.gz",
  "type" : "file",
  "size" : 213,
  "created" : "2026-12-21T11:49:28.185Z",
  "created_by" : "admin",
  "modified" : "2026-12-21T11:49:28.185Z",
  "modified_by" : "admin",
  "updated" : "2026-12-21T11:49:28.436Z"
} ],
"range" : {
  "start_pos" : 0,
  "end_pos" : 1,
  "total" : 1
}
}
```

</details>


<details>
  <summary>ДЗ 2</summary>

## Pro 1. Retention: чистка старых версий
Что делаем: скрипт, который оставляет только 2 последние версии myapp, остальные удаляет.

Добавила ещё версий, проверка:

```
irinauvarova@Mac task06-build-app % curl -s -u admin:4467844Ira \
  http://localhost:8081/artifactory/api/storage/myapp-local/myapp/ | grep uri
    "uri" : "/1.0.0",
    "uri" : "/1.0.1",
    "uri" : "/1.0.1-checked",
    "uri" : "/1.0.2",
    "uri" : "/1.0.3",
    "uri" : "/1.0.4",
  "uri" : "http://localhost:8081/artifactory/api/storage/myapp-local/myapp"

```
```
(base) irinauvarova@Mac pro01-cleanup % chmod +x cleanup.sh
./cleanup.sh
Найдено версий: 6, оставляем последние 2
Удалено: 1.0.0
Удалено: 1.0.1
Удалено: 1.0.1-checked
Удалено: 1.0.2
```

```
(base) irinauvarova@Mac pro01-cleanup % curl -s -u admin:_____ \
  http://localhost:8081/artifactory/api/storage/myapp-local/myapp/ | grep uri
    "uri" : "/1.0.3",
    "uri" : "/1.0.4",
  "uri" : "http://localhost:8081/artifactory/api/storage/myapp-local/myapp"
```

## Pro 2. publish.sh — настоящий скрипт публикации
Что делаем: собираем в один скрипт всё, что делали руками в заданиях 6–14: упаковка, загрузка, проверка результата.


Скрипт:
```
#!/usr/bin/env bash
# publish.sh — упаковка и публикация артефакта с проверкой результата
# Использование: ./publish.sh <версия>
set -euo pipefail

VERSION="${1:?Использование: ./publish.sh <версия>}"
PASSWORD="4467844Ira"   # ВПИШИТЕ пароль
REPO="myapp-local"
ART_URL="http://localhost:8081/artifactory"
ART_NAME="myapp-$VERSION.tar.gz"

# 1. Упаковка каталога myapp в архив $ART_NAME (как в задании 6)
tar -czf "$ART_NAME" -C myapp .

# 2. Загружаем и запоминаем HTTP-код ответа
CODE=$(curl -s -u "admin:$PASSWORD" -o /dev/null -w "%{http_code}" \
  -T "$ART_NAME" \
  "$ART_URL/$REPO/myapp/$VERSION/$ART_NAME")

# 3. Код успешной загрузки — 201 (Created)
if [[ "$CODE" == "201" ]]; then
  echo "Опубликовано: $REPO/myapp/$VERSION/$ART_NAME"
else
  echo "Ошибка публикации: HTTP $CODE" >&2
  exit 1
fi

```

Результат:

``` (base) irinauvarova@Mac task06-build-app % chmod +x publish.sh
./publish.sh 1.1.0
Опубликовано: myapp-local/myapp/1.1.0/myapp-1.1.0.tar.gz

```

## Pro 3. deploy.sh — скрипт деплоя
Что делаем: вторую половину пайплайна. Сервер сам находит в Artifactory последнюю версию и разворачивает её.

Скрипт: 

```
#!/usr/bin/env bash
# deploy.sh — находит последнюю версию myapp и распаковывает в deploy/
set -euo pipefail

PASSWORD="4467844Ira"   # ВПИШИТЕ пароль
REPO="myapp-local"
ART_URL="http://localhost:8081/artifactory"

versions=$(curl -fsS -u "admin:$PASSWORD" "$ART_URL/api/storage/$REPO/myapp/" \
  | grep -o '"uri" : "/[^"]*"' \
  | sed 's#"uri" : "/##; s#"##' \
  | sort -V)

# 1. ВПИШИТЕ: как взять последнюю строку списка:
latest=$(echo "$versions" | tail -n 1)
echo "Последняя версия: $latest"

file="myapp-$latest.tar.gz"
curl -fsS -u "admin:$PASSWORD" -o "/tmp/$file" \
  "$ART_URL/$REPO/myapp/$latest/$file"

rm -rf deploy && mkdir deploy
# 2. ВПИШИТЕ команду распаковки /tmp/$file в каталог deploy:

tar -xzf "/tmp/$file" -C deploy

echo "Развёрнута версия: $(cat deploy/VERSION)"
```
Проверка: 
```
(base) irinauvarova@Mac pro03-deploy % chmod +x deploy.sh                                              
./deploy.sh
Последняя версия: 1.1.0
Развёрнута версия: 1.1.0
```

## Pro 4. Права доступа
Что делаем: создаём пользователя developer, которому можно публиковать, но нельзя удалять, и проверяем, что ограничение работает.

```
(base) irinauvarova@Mac artifactory-lab-students % echo "test" > test.txt
curl -u developer:59396Iii! -T test.txt \
  -w "\nHTTP-код: %{http_code}\n" \
  http://localhost:8081/artifactory/myapp-local/developer-test/test.txt
{
  "repo" : "myapp-local",
  "path" : "/developer-test/test.txt",
  "created" : "2026-12-21T18:20:11.995Z",
  "createdBy" : "developer",
  "downloadUri" : "http://localhost:8081/artifactory/myapp-local/developer-test/test.txt",
  "mimeType" : "text/plain",
  "size" : "5",
  "checksums" : {
    "sha1" : "4e1243bd22c66e76c2ba9eddc1f91394e57f9f83",
    "md5" : "d8e8fca2dc0f896fd7cb4cb0031ba249",
    "sha256" : "f2ca1bb6c7e907d06dafe4687e579fce76b37e4e93b7605022da52e6ccc26fd2"
  },
  "originalChecksums" : {
    "sha256" : "f2ca1bb6c7e907d06dafe4687e579fce76b37e4e93b7605022da52e6ccc26fd2"
  },
  "uri" : "http://localhost:8081/artifactory/myapp-local/developer-test/test.txt"
}
HTTP-код: 201
```
Код 201, значит загрузка прошла.

```
(base) irinauvarova@Mac artifactory-lab-students % curl -u developer:59396Iii! -X DELETE \
  -w "\nHTTP-код: %{http_code}\n" \
  http://localhost:8081/artifactory/myapp-local/developer-test/test.txt
{
  "errors" : [ {
    "status" : 403,
    "message" : "Artifact deletion error: Not enough permissions to delete/overwrite all artifacts under 'myapp-local/developer-test/test.txt' (user: 'developer' needs DELETE permission)."
  } ]
}
HTTP-код: 403

```
Удаление запрещено. 


**Почему CI-пользователю не дают право удалять:** принцип наименьших привилегий. CI-учётной записи нужно только публиковать артефакты; право Delete/Overwrite позволяет удалять или перезаписывать уже опубликованное. При утечке учётных данных CI злоумышленник не сможет подменить или удалить существующие артефакты, что защищает целостность цепочки поставок.

## Pro 5. Секреты: убираем пароль из скриптов
Что делаем: избавляемся от пароля в открытом виде в файлах.

Проверка запуска с переменной:
```
irinauvarova@Mac task06-build-app % export ART_PASSWORD='тут_был_пароль'                                
./publish.sh 1.2.0
Опубликовано: myapp-local/myapp/1.2.0/myapp-1.2.0.tar.gz
```
Настройка netrc, проверка работы:
```
(base) irinauvarova@Mac task06-build-app % cat > ~/.netrc <<EOF
machine localhost
login admin
password тут_живёт_пароль
EOF
chmod 600 ~/.netrc
(base) irinauvarova@Mac task06-build-app % curl -n http://localhost:8081/artifactory/api/repositories
[ {
  "key" : "example-repo-local",
  "description" : "Example artifactory repository",
  "type" : "LOCAL",
  "url" : "http://localhost:8081/artifactory/example-repo-local",
  "packageType" : "Generic"
}, {
  "key" : "myapp-local",
  "description" : "",
  "type" : "LOCAL",
  "url" : "http://localhost:8081/artifactory/myapp-local",
  "packageType" : "Generic"
} ]%     
```   

**Какой способ выбрала бы для CI-сервера и почему:** для CI-сервера выбрала бы **переменную окружения** (Способ 1). В CI секреты обычно передаются через переменные окружения или секреты CI-системы (GitHub Actions Secrets, GitLab CI Variables и т.п.), а не через файлы в домашнем каталоге. Переменные окружения не попадают в репозиторий, их можно централизованно управлять и ротировать, а также ограничивать доступ к ним на уровне CI-системы. `~/.netrc` удобен для локальной работы, но в CI он требует создания файла на агенте, что менее безопасно и хуже управляется.

## Pro 6. Remote-репозиторий: кэш для внешнего мира

Что делаем: подключаем Maven Central через Artifactory и смотрим, как работает кэширование.

Время 1й и 2й загрузки:
```
(base) irinauvarova@Mac ~ % time curl -s -u admin:4467844Ira -o /dev/null \
  http://localhost:8081/artifactory/maven-central/junit/junit/4.13.2/junit-4.13.2.jar
curl -s -u admin:4467844Ira -o /dev/null   0,02s user 0,02s system 1% cpu 2,189 total
(base) irinauvarova@Mac ~ % time curl -s -u admin:4467844Ira -o /dev/null \
  http://localhost:8081/artifactory/maven-central/junit/junit/4.13.2/junit-4.13.2.jar
curl -s -u admin:4467844Ira -o /dev/null   0,02s user 0,02s system 27% cpu 0,133 total
```
Скриншот кэша в дереве:

![Скриншот](images/pro6.png)

Ключевое различие между remote и local-репозиторием в Artifactory заключается в направлении потока артефактов и правах на запись: local-репозиторий — это место, куда загружаем, remote-репозиторий — это место, откуда скачиваем.

## Pro 7. Virtual-репозиторий: один URL поверх всего
Что делаем: объединяем local и remote под одним адресом.

Cкачиваем внешний пакет через virtual:
```
irinauvarova@Mac artifactory-lab-students % curl -s -u admin:пароль -o /dev/null -w "%{http_code}\n" \
  http://localhost:8081/artifactory/myapp-all/junit/junit/4.13.2/junit-4.13.2.jar
200
```
Если в local и remote лежит файл с одинаковым путём, virtual-репозиторий вернёт файл из того репозитория, который стоит первым в списке. Порядок важен для безопасности, потому что при атаке dependency confusion злоумышленник публикует в публичном репозитории артефакт с именем внутреннего пакета и более высокой версией. Если remote стоит первым, сборка скачает вредоносный артефакт вместо внутреннего. Поэтому local-репозитории должны стоять первыми — тогда Artifactory сначала проверит внутренние артефакты и не позволит внешнему репозиторию подменить их.

</details>