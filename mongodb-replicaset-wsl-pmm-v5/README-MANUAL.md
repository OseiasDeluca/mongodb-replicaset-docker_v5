# Passos manuais — MongoDB Replica Set + PMM 3

Execute **uma linha por vez** no terminal **Ubuntu (WSL)**.  
Se `docker` falhar, troque por `docker.exe`.

Pasta do projeto:

```bash
cd ~/projects/mongodb-replicaset-wsl-pmm-v5
```

---

## A) Limpar tudo (containers + volumes)

```bash
docker rm -f mongo-rs-1 mongo-rs-2 mongo-rs-3 pmm-server pmm-client
```

```bash
docker compose down -v --remove-orphans
```

```bash
docker ps -a | grep -E 'mongo|pmm'
```

(Não deve listar nada.)

---

## B) Subir MongoDB

```bash
docker compose up -d mongo1 mongo2 mongo3
```

```bash
docker compose ps
```

Aguarde os 3 ficarem **healthy** (~30 s).

---

## C) Inicializar replica set rs0

```bash
docker cp scripts/init-replicaset.js mongo-rs-1:/tmp/init-replicaset.js
```

```bash
docker exec mongo-rs-1 mongosh --quiet --file /tmp/init-replicaset.js
```

```bash
docker exec mongo-rs-1 mongosh --quiet --eval "rs.status()"
```

Esperado: 1 **PRIMARY**, 2 **SECONDARY**.

---

## D) Subir PMM Server

```bash
docker compose up -d pmm-server
```

Aguarde **2–5 min** na primeira vez.

```bash
docker compose ps pmm-server
```

```bash
curl -I http://localhost:8080
```

```bash
curl -k -I https://localhost:8443
```

Navegador: **http://localhost:8080** — login `admin` / `admin`

---

## E) Subir PMM Client (setup automático — sem sleep)

```bash
docker compose up -d pmm-client
```

```bash
docker ps --filter name=pmm-client
```

```bash
docker logs pmm-client --tail 20
```

Aguarde ~30 s e teste rede:

```bash
docker exec pmm-client curl -k -I https://pmm-server:8443
```

---

## F) Aguardar agent e registrar MongoDB

```bash
docker exec pmm-client pmm-admin status --wait=120s
```

Se falhar, setup manual:

```bash
docker exec pmm-client pmm-agent setup --config-file=/usr/local/percona/pmm/config/pmm-agent.yaml --server-address=pmm-server:8443 --server-username=admin --server-password=admin --server-insecure-tls
```

```bash
docker exec pmm-client pmm-admin status --wait=90s
```

Registrar os 3 nós:

```bash
docker exec pmm-client pmm-admin add mongodb --service-name=mongo-rs-1 --host=mongo1 --port=27017 --query-source=profiler
```

```bash
docker exec pmm-client pmm-admin add mongodb --service-name=mongo-rs-2 --host=mongo2 --port=27017 --query-source=profiler
```

```bash
docker exec pmm-client pmm-admin add mongodb --service-name=mongo-rs-3 --host=mongo3 --port=27017 --query-source=profiler
```

```bash
docker exec pmm-client pmm-admin list
```

---

## G) Conexão MongoDB

```text
mongodb://localhost:27017,localhost:27018,localhost:27019/?replicaSet=rs0
```

```bash
docker exec -it mongo-rs-1 mongosh "mongodb://localhost:27017,localhost:27018,localhost:27019/?replicaSet=rs0"
```

---

## H) Erros comuns

| Problema | Solução |
|----------|---------|
| `pmm-client` Restarting | `docker rm -f pmm-client` e repita seção **E** (pmm-server deve estar healthy antes) |
| `pmm-agent is not running` | Repita seção **F** (setup manual) |
| `localhost:8080` não abre | `docker logs pmm-server` — aguarde 3 min; aumente RAM no `.wslconfig` |
| `No such container` | Container não criado — repita o passo correspondente |
| `unexpected sleep` | Removido do projeto — use `docker compose up -d pmm-client` (seção E) |

---

## I) Parar / apagar

```bash
docker compose down
```

```bash
docker compose down -v
```
