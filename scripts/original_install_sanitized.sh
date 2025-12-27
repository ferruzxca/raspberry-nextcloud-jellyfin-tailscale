#!/bin/bash
# Script original (SANITIZADO para GitHub).
# Nota: NO incluyas passwords reales en repos públicos.
# Este script se usó como base para instalar Nextcloud + Jellyfin con Docker.

echo "Configurando raspberry_pi"
echo "Actualizando El Sistema (Esto puede tardar unos minutos...)"
if sudo apt update && sudo apt upgrade -y; then
  echo "Sistema Actualizado"
else
  echo "Error al Actualizar el Sistema"
  exit 1
fi

if [ -z "$IP_ADDRESS" ]; then
  IP_ADDRESS=$(hostname -I | awk '{print $1}')
fi
IPMSG=$IP_ADDRESS

echo "Instalación de Docker y Docker Compose"
echo "Verificando si Docker está instalado..."

if ! command -v docker &> /dev/null; then
  echo "Docker no está instalado. Instalando Docker..."
  sudo apt update
  sudo apt install -y ca-certificates curl gnupg
  sudo mkdir -p /etc/apt/keyrings
  curl -fsSL https://download.docker.com/linux/debian/gpg | sudo gpg --dearmor -o /etc/apt/keyrings/docker.gpg
  echo "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.gpg] https://download.docker.com/linux/debian $(lsb_release -cs) stable" | sudo tee /etc/apt/sources.list.d/docker.list > /dev/null
  sudo apt update
  sudo apt install -y docker-ce docker-ce-cli containerd.io
  sudo systemctl start docker
  sudo systemctl enable docker
else
  echo "Docker ya está instalado."
fi

echo "Verificando si Docker Compose está instalado (como plugin o standalone)"
if ! docker compose version &> /dev/null && ! command -v docker-compose &> /dev/null; then
  echo "Docker Compose no está instalado. Instalando Docker Compose..."
  sudo apt update
  sudo apt install -y docker-buildx-plugin docker-compose-plugin
else
  echo "Docker Compose ya está instalado."
fi

docker --version
docker compose version || docker-compose --version

# Nextcloud (originalmente /opt/nextcloud). Recomendado: /mnt/disco1/nextcloud
# Jellyfin (originalmente /opt/jellyfin). Recomendado: /mnt/disco1/jellyfin

echo "Fin (ver README para versión recomendada y persistente en HDD)."
