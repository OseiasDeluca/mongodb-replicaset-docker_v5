# Passos automáticos — MongoDB Replica Set + PMM 3

Use os **scripts** no terminal **Ubuntu (WSL)**.

Pasta do projeto:

```bash
cd ~/projects/mongodb-replicaset-wsl-pmm-v5
```

---

## Pré-requisitos

- Ubuntu no WSL (`wsl --set-default Ubuntu`)
- Docker Desktop aberto — **Engine running**
- WSL Integration → Ubuntu **ON**
- RAM WSL **8 GB+** (`.wslconfig`)

---

## Instalação completa (do zero)

### 1) Limpar tudo

```bash
FORCE=1 bash scripts/clean-all.sh
```

### 2) Corrigir line endings (se veio do Windows)

```bash
bash scripts/fix-line-endings.sh
```

### 3) Validar Docker

```bash
bash scripts/run.sh check
```

### 4) Instalar tudo

```bash
bash scripts/run.sh install
```

O script faz: MongoDB → PMM Server → PMM Client → init rs0 → pmm-setup → registra nós.

### 5) Conferir

```bash
bash scripts/run.sh status
```

```bash
bash scripts/run.sh ps
```

---

## Comandos úteis

```bash
bash scripts/run.sh clean      # apaga tudo (pede SIM)
bash scripts/run.sh install   # instala do zero
bash scripts/run.sh pmm       # só (re)configura PMM + registra Mongo
bash scripts/run.sh init      # só rs.initiate
bash scripts/run.sh status    # rs.status()
bash scripts/run.sh ps        # docker compose ps
bash scripts/run.sh down      # para containers
```

---

## Refazer tudo

```bash
FORCE=1 bash scripts/clean-all.sh
bash scripts/run.sh install
```

---

## Acessar

| Serviço | URL |
|---------|-----|
| PMM | http://localhost:8080 (`admin` / `admin`) |
| MongoDB | `mongodb://localhost:27017,localhost:27018,localhost:27019/?replicaSet=rs0` |

---

## Senha PMM alterada

```bash
cp .env.example .env
nano .env
```

```env
PMM_ADMIN_USER=admin
PMM_ADMIN_PASSWORD=sua_senha
```

```bash
bash scripts/run.sh pmm
```

---

## Erros comuns

| Problema | Comando |
|----------|---------|
| pmm-client Restarting | `docker rm -f pmm-client` + `docker compose up -d pmm-client` + `bash scripts/run.sh pmm` |
| pmm-agent not running | `bash scripts/run.sh pmm` |
| Containers antigos | `FORCE=1 bash scripts/clean-all.sh` |
| pipefail / CRLF | `bash scripts/fix-line-endings.sh` |

---

## Estrutura dos scripts

| Script | Função |
|--------|--------|
| `clean-all.sh` | Remove containers e volumes |
| `install.sh` | Instalação completa |
| `pmm-setup.sh` | Agent PMM + registro MongoDB |
| `init-replicaset.sh` | rs.initiate |
| `run.sh` | Atalhos |
