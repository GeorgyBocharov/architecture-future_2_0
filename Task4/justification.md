# Terraform медицинского контура

## Диаграмма развертывания

Схема: [deployment-diagram.puml](deployment-diagram.puml). Конфиг поднимает **инфраструктуру** среза ЭМК в Yandex Cloud: сеть, диски, VM. Приложения (Go, KrakenD, nginx, PostgreSQL, Redis, k8s) на эти VM ставит CI или админ — Terraform их не описывает.

![фото](deployment-diagram.png)

---

## Команды

Рабочая директория — `Task4/`. Нужны аккаунт Yandex Cloud, `cloud_id` и `folder_id` в `terraform.tfvars`, SSH-ключ по пути из переменной.

| Команда | Описание |
|---|---|
| `terraform init` | Скачивает провайдер `yandex-cloud/yandex`, готовит backend состояния |
| `terraform plan` | Сравнивает код с облаком, показывает, что будет создано/изменено, ничего не трогает |
| `terraform apply` | Создаёт или меняет ресурсы из `main.tf` |
| `terraform output` | Печатает IP и id сети/дисков после apply |
| `terraform destroy` | Удаляет всё, что этот проект создал |

Состояние (`terraform.tfstate`) — список уже созданных объектов. Без него Terraform не знает, какие VM «его».

## Файлы проекта

| Файл | Описание |
|---|---|
| `main.tf` | Ресурсы и связи: сеть → подсеть → SG → диск → VM |
| `variables.tf` | Входные параметры без секретов в коде |
| `terraform.tfvars` | Конкретные значения (зона, имена VM, CIDR, пути). Сюда подставляют свои `cloud_id` / `folder_id` |
| `outputs.tf` | Что удобно забрать после деплоя: публичные IP нод и id сети |

`cloud_id`, `folder_id` и биллинг в Terraform нет: folder уже есть в консоли (на схеме — «вручную»). SSH-ключ тоже создаётся руками, в metadata VM кладётся только публичная часть.

## main.tf

Провайдер ходит в Yandex Cloud в зоне `var.zone`. Образ Ubuntu берётся data-источником `ubuntu-2204-lts` — диск не хранит ISO в git.

**Сеть** (`yandex_vpc_network` + `yandex_vpc_subnet` + `yandex_vpc_security_group`):

- VPC и подсеть `10.10.0.0/24` — все VM в одном сегменте, БД и Redis не торчат в интернет лишними портами.
- SG: SSH и Kubernetes API (6443) с `admin_cidr`; 80/443 снаружи (nginx и gateway); 5432 и 6379 только из подсети (Postgres и Redis). Исходящий трафик открыт.

**Диски и VM** создаются циклом по именам `node_names` + `stateful_names`:

| Имя VM | Роль на схеме |
|---|---|
| `k8s-1`, `k8s-2`, `k8s-3` | Ноды кластера: emr-service, schedule-service, med-auth |
| `patient-nginx` | nginx ЛК пациента |
| `api-gateway` | KrakenD, вход в медконтур |
| `redis` | кеш JWT для med-auth |
| `emr-db`, `schedule-db` | PostgreSQL карты и записи |

У каждой VM свой **boot disk** (network-ssd, 15 ГБ, образ Ubuntu): с него грузится ОС. Данные ЭМК не на дисках k8s, а в Postgres на `emr-db` (файлы БД лежат на boot disk этой VM). `nat = true` — чтобы был публичный IP для SSH и отладки.

Связи как на диаграмме: диск привязан к инстансу (`boot_disk.disk_id`), инстанс — к подсети и SG. Имя диска совпадает с именем VM (`k8s-1-boot` и т.д.).

