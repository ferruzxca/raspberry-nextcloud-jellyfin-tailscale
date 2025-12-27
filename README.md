# Raspberry Cloud Stack: Nextcloud + Jellyfin + Tailscale (HTTPS, sin dominio)

Stack real montado en Raspberry (Docker) con:
- **Nextcloud** (con MariaDB) en disco externo (1TB) y acceso remoto **seguro** vía **Tailscale Serve (HTTPS)**.
- **Jellyfin** en el mismo disco, publicado en **/jellyfin** por el mismo hostname HTTPS.
- **Carpeta compartida de Media**: subes desde Nextcloud y Jellyfin lo consume como biblioteca.
- Buenas prácticas: persistencia fuera de microSD, permisos con ACL, comandos de verificación y troubleshooting.

> Objetivo: “Todo persistente en el HDD, acceso remoto gratis (sin dominio) y bonito con HTTPS”.

---

## Arquitectura (resumen)

- Disco externo montado: `/mnt/disco1` (ext4)
- Nextcloud (Docker):
  - Datos + config: `/mnt/disco1/nextcloud/data` → `/var/www/html`
  - MariaDB: `/mnt/disco1/nextcloud/db` → `/var/lib/mysql`
- Jellyfin (Docker):
  - Config: `/mnt/disco1/jellyfin/config` → `/config`
  - Cache: `/mnt/disco1/jellyfin/cache` → `/cache`
  - Media: `/mnt/disco1/jellyfin/media` → `/media`
- Tailscale Serve (HTTPS, tailnet):
  - `https://<tu-host>.tail*.ts.net/` → Nextcloud (`127.0.0.1:8080`)
  - `https://<tu-host>.tail*.ts.net/jellyfin` → Jellyfin (`127.0.0.1:8096`)

---

## Requisitos

- Raspberry con Debian/Raspberry Pi OS
- Docker + Docker Compose plugin
- Disco externo montado en `/mnt/disco1` (ext4 recomendado)
- Tailscale instalado y el nodo ya autenticado en tu tailnet

---

## 1) Montaje del disco (persistente)

Ejemplo con UUID (ajusta el UUID al tuyo):

```bash
sudo cp -a /etc/fstab /etc/fstab.bak.$(date +%F-%H%M%S)
echo 'UUID=<TU-UUID>  /mnt/disco1  ext4  defaults,nofail,x-systemd.automount,x-systemd.device-timeout=10  0  2' | sudo tee -a /etc/fstab
sudo mount -a
findmnt /mnt/disco1
df -hT /mnt/disco1
```

---

## 2) Nextcloud (Docker) — en el disco

### 2.1 Variables (NO subas secrets a GitHub)
Crea el `.env` en `compose/nextcloud/` a partir del ejemplo:

```bash
cd compose/nextcloud
cp .env.example .env
nano .env
```

### 2.2 Levantar
```bash
cd compose/nextcloud
sudo docker compose up -d
sudo docker ps
```

### 2.3 Verificar datadirectory
```bash
sudo docker exec -u www-data nextcloud_app php /var/www/html/occ config:system:get datadirectory
```

---

## 3) Jellyfin (Docker) — en el disco

```bash
cd compose/jellyfin
sudo docker compose up -d
sudo docker ps | grep jellyfin
```

Acceso local:
- `http://<IP-LAN>:8096`

Acceso por Tailscale (tailnet):
- `http://<IP-TS>:8096`

---

## 4) HTTPS “bonito” (Tailscale Serve)

### 4.1 Publicar Nextcloud en `/` (HTTPS 443 dentro del tailnet)
```bash
sudo tailscale serve reset
sudo tailscale serve --bg 8080
tailscale serve status
```

### 4.2 Publicar Jellyfin en `/jellyfin`
```bash
sudo tailscale serve --bg --set-path=/jellyfin 8096
tailscale serve status
```

### 4.3 Base URL en Jellyfin (obligatorio para subpath)
En Jellyfin:
`Dashboard → Networking → Base URL`:
```
/jellyfin
```
Luego:
```bash
sudo docker restart jellyfin
```

---

## 5) Carpeta “Media” compartida (Nextcloud → Jellyfin)

### 5.1 Permisos con ACL (Nextcloud escribe, Jellyfin lee)
```bash
sudo apt update
sudo apt install -y acl

sudo mkdir -p /mnt/disco1/jellyfin/media/{Movies,Series,Music,Photos}

# owner lógico
sudo chown -R nxcloud:nxcloud /mnt/disco1/jellyfin/media
sudo chmod -R 775 /mnt/disco1/jellyfin/media

# Nextcloud (www-data=33) RWX, Jellyfin (uid 1000) RX
sudo setfacl -R  -m u:33:rwx,u:1000:rx /mnt/disco1/jellyfin/media
sudo setfacl -R -d -m u:33:rwx,u:1000:rx /mnt/disco1/jellyfin/media
```

### 5.2 Montar media en el contenedor de Nextcloud
En `compose/nextcloud/docker-compose.yml` ya viene:
- `/mnt/disco1/jellyfin/media:/media`

### 5.3 Habilitar External Storage en Nextcloud y apuntar a `/media`
```bash
sudo docker exec -u www-data nextcloud_app php /var/www/html/occ app:enable files_external
```

Luego en Nextcloud (UI):
`Admin → Settings → External storages`:
- Folder name: `Media`
- Type: `Local`
- Path: `/media`

### 5.4 Bibliotecas en Jellyfin
- Movies → `/media/Movies`
- Series → `/media/Series`
- Music → `/media/Music`
- Photos → `/media/Photos`

---

## 6) Monitoreo (opcional): Netdata

Instalación correcta (ojo con redirects):
```bash
sudo apt update
sudo apt install -y curl
curl -fsSL https://get.netdata.cloud/kickstart.sh -o /tmp/netdata-kickstart.sh
sudo bash /tmp/netdata-kickstart.sh --stable-channel --disable-telemetry --dont-wait
```

Panel local:
- `http://<IP-LAN>:19999`

---

## Troubleshooting rápido

### “/jellyfin no abre, solo :8443”
Falta Base URL:
- En Jellyfin setea `Base URL = /jellyfin` y reinicia el contenedor.

### Nextcloud marca “Strict-Transport-Security header not set”
Con Tailscale Serve (TLS terminación fuera del contenedor), ese header depende del proxy.
Puedes vivir con el warning; si quieres HSTS estricto, necesitas reverse proxy controlado (Caddy/Nginx) *dentro* del path TLS.

### Verificación de puertos
```bash
sudo ss -lntp | egrep ':(8080|8096|19999)\b' || true
sudo docker ps --format "table {{.Names}}\t{{.Status}}\t{{.Ports}}"
tailscale status
tailscale serve status
```

---

## Estructura del repo

- `compose/nextcloud/` → Nextcloud + MariaDB (+ mount /media)
- `compose/jellyfin/` → Jellyfin
- `scripts/` → script original y script recomendado (sin secrets)
- `docs/` → notas y guías

---

## Seguridad (muy importante)
- NO publiques contraseñas reales en GitHub.
- Usa `.env` (excluido por `.gitignore`) y rota credenciales si alguna vez se filtraron.
- Dentro de tailnet, HTTPS y acceso están controlados por Tailscale.

