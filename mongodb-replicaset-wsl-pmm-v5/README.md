# MongoDB Replica Set + PMM 3 (WSL)

Lab **MongoDB 7** (replica set `rs0`, 3 nós) + **Percona PMM 3**.

| Serviço | Container | Porta |
|---------|-----------|-------|
| MongoDB | mongo-rs-1/2/3 | 27017–27019 |
| PMM UI | pmm-server | **8080** |
| PMM agent | pmm-client | — |

O `pmm-client` usa **setup oficial** (`PMM_AGENT_SETUP=1`) — **sem** `sleep infinity`.

---

## Escolha o guia

| Guia | Quando usar |
|------|-------------|
| **[README-AUTOMATICO.md](README-AUTOMATICO.md)** | Scripts `bash scripts/run.sh install` |
| **[README-MANUAL.md](README-MANUAL.md)** | Comandos `docker` um a um |

---

## Início rápido (automático)

```bash
cd ~/projects/mongodb-replicaset-wsl-pmm-v5
FORCE=1 bash scripts/clean-all.sh
bash scripts/fix-line-endings.sh
bash scripts/run.sh install
```

## Início rápido (manual)

Ver **[README-MANUAL.md](README-MANUAL.md)** — seções A → G.

---

## Acesso

- **PMM:** http://localhost:8080 (`admin` / `admin`)
- **MongoDB:** `mongodb://localhost:27017,localhost:27018,localhost:27019/?replicaSet=rs0`

---

## Pré-requisitos

1. Ubuntu no WSL
2. Docker Desktop + WSL Integration
3. RAM WSL 8 GB+ (`config/wslconfig.example`)
4. Portas 27017–27019 e 8080 livres

---

## GitHub

Ver **[GITHUB.md](GITHUB.md)**.
