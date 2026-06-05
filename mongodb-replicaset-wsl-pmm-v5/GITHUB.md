# GitHub

```bash
cd ~/projects/mongodb-replicaset-wsl-pmm-v5
git init && git branch -M main
git add .
git commit -m "MongoDB replica set rs0 + PMM 3 (WSL v5)"
git remote add origin https://github.com/SEU_USUARIO/mongodb-replicaset-wsl-pmm-v5.git
git push -u origin main
```

Clone na máquina nova:

```bash
git clone https://github.com/SEU_USUARIO/mongodb-replicaset-wsl-pmm-v5.git
cd mongodb-replicaset-wsl-pmm-v5
FORCE=1 bash scripts/clean-all.sh
bash scripts/run.sh install
```
