#!/usr/bin/env bash
set -euo pipefail

# Instalación recomendada (sin secrets hardcodeados):
# - Nextcloud en /mnt/disco1/nextcloud
# - Jellyfin en /mnt/disco1/jellyfin
# - Media compartida en /mnt/disco1/jellyfin/media
# - Tailscale Serve para HTTPS (tailnet)

echo "[1/6] Paquetes base"
sudo apt update
sudo apt install -y ca-certificates curl gnupg acl

echo "[2/6] Docker (si falta)"
if ! command -v docker >/dev/null 2>&1; then
  sudo install -m 0755 -d /etc/apt/keyrings
  curl -fsSL https://download.docker.com/linux/debian/gpg | sudo gpg --dearmor -o /etc/apt/keyrings/docker.gpg
  sudo chmod a+r /etc/apt/keyrings/docker.gpg
  echo "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.gpg] https://download.docker.com/linux/debian $(. /etc/os-release && echo "$VERSION_CODENAME") stable"     | sudo tee /etc/apt/sources.list.d/docker.list >/dev/null
  sudo apt update
  sudo apt install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin
  sudo systemctl enable --now docker
fi

echo "[3/6] Directorios persistentes (HDD)"
sudo mkdir -p /mnt/disco1/nextcloud/{data,db}
sudo mkdir -p /mnt/disco1/jellyfin/{config,cache,media/{Movies,Series,Music,Photos}}

echo "[4/6] ACL para Media (Nextcloud write, Jellyfin read)"
sudo chown -R nxcloud:nxcloud /mnt/disco1/jellyfin/media || true
sudo chmod -R 775 /mnt/disco1/jellyfin/media
sudo setfacl -R  -m u:33:rwx,u:1000:rx /mnt/disco1/jellyfin/media
sudo setfacl -R -d -m u:33:rwx,u:1000:rx /mnt/disco1/jellyfin/media

echo "[5/6] Levantar Nextcloud/Jellyfin: ver README (usa .env)"
echo " - compose/nextcloud -> cp .env.example .env; docker compose up -d"
echo " - compose/jellyfin  -> docker compose up -d"

echo "[6/6] HTTPS con Tailscale Serve"
echo "sudo tailscale serve reset"
echo "sudo tailscale serve --bg 8080"
echo "sudo tailscale serve --bg --set-path=/jellyfin 8096"

echo "Listo."
