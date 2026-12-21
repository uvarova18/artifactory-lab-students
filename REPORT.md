# Лабораторная работа: JFrog Artifactory

**Что делаем:** поднимаем свой менеджер артефактов и учимся работать
с ним из командной строки: публиковать, скачивать, проверять,
автоматизировать.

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