# Setup paso a paso (checklist)

## Disco
1. Montar `/mnt/disco1` por UUID en `/etc/fstab`
2. Verificar:
   - `findmnt /mnt/disco1`
   - `df -hT /mnt/disco1`

## Nextcloud
1. `cd compose/nextcloud`
2. `cp .env.example .env` y configurar
3. `sudo docker compose up -d`
4. Verificar:
   - `sudo docker ps`
   - `occ config:system:get datadirectory`

## Jellyfin
1. `cd compose/jellyfin`
2. `sudo docker compose up -d`
3. Verificar puerto 8096 y logs.

## Tailscale Serve
1. Publicar Nextcloud:
   - `sudo tailscale serve reset`
   - `sudo tailscale serve --bg 8080`
2. Publicar Jellyfin en subpath:
   - `sudo tailscale serve --bg --set-path=/jellyfin 8096`
3. En Jellyfin:
   - Base URL = `/jellyfin`
   - reiniciar contenedor

## Media compartida
1. ACL en `/mnt/disco1/jellyfin/media`
2. Mount `/media` dentro de Nextcloud
3. Nextcloud: External storage (Local) → `/media`
4. Jellyfin: Bibliotecas → `/media/<tipo>`
