#!/usr/bin/env bash
# Prepara una instancia EC2 nueva (Ubuntu 24.04) para GastroMind. Se corre UNA vez, conectado por SSH:
#   curl -fsSL https://raw.githubusercontent.com/diegoz-netizen/GastroMind-SpringBoot/main/deploy/preparar_servidor.sh -o preparar_servidor.sh
#   bash preparar_servidor.sh
# Hace: Docker y su plugin de Compose, 2 GB de swap, zona horaria de Lima y los dos repos clonados uno al lado del otro.
set -euo pipefail

echo "== 1/4 Docker"
if ! command -v docker >/dev/null; then
  sudo apt-get update -y
  sudo apt-get install -y ca-certificates curl git
  sudo install -m 0755 -d /etc/apt/keyrings
  sudo curl -fsSL https://download.docker.com/linux/ubuntu/gpg -o /etc/apt/keyrings/docker.asc
  sudo chmod a+r /etc/apt/keyrings/docker.asc
  echo "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.asc] https://download.docker.com/linux/ubuntu $(. /etc/os-release && echo "$VERSION_CODENAME") stable" \
    | sudo tee /etc/apt/sources.list.d/docker.list >/dev/null
  sudo apt-get update -y
  sudo apt-get install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin
  sudo usermod -aG docker "$USER"
fi
docker --version || true

echo "== 2/4 Swap de 2 GB (la t3.small tiene 2 GB de RAM; compilar Spring y React la necesita)"
if ! swapon --show | grep -q /swapfile; then
  sudo fallocate -l 2G /swapfile
  sudo chmod 600 /swapfile
  sudo mkswap /swapfile
  sudo swapon /swapfile
  echo '/swapfile none swap sw 0 0' | sudo tee -a /etc/fstab >/dev/null
fi
free -h

echo "== 3/4 Zona horaria"
sudo timedatectl set-timezone America/Lima

echo "== 4/4 Repositorios"
mkdir -p ~/gastromind && cd ~/gastromind
[ -d GastroMind-SpringBoot ] || git clone https://github.com/diegoz-netizen/GastroMind-SpringBoot.git
[ -d GastroMind-Django ] || git clone https://github.com/diegoz-netizen/GastroMind-Django.git
cp -n GastroMind-SpringBoot/deploy/.env.prod.example GastroMind-SpringBoot/deploy/.env.prod

echo
echo "Listo. Siguientes pasos (ver docs/DESPLIEGUE_AWS.md):"
echo "  1. Cerrar la sesión SSH y volver a entrar (para usar docker sin sudo)."
echo "  2. Completar ~/gastromind/GastroMind-SpringBoot/deploy/.env.prod (nano)."
echo "  3. cd ~/gastromind/GastroMind-SpringBoot && docker compose -f docker-compose.prod.yml --env-file deploy/.env.prod up -d --build"
