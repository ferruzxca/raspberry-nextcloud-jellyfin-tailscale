# Troubleshooting

## Jellyfin compose “undefined volume jelly”
Causa: `jelly:/media` sin definir el volumen. Solución: bind mount a `/mnt/disco1/jellyfin/media:/media`.

## Nextcloud 503 / mantenimiento
Ver:
```bash
sudo docker exec -u www-data nextcloud_app php /var/www/html/occ maintenance:mode --off
sudo docker logs --tail 200 nextcloud_app
sudo docker logs --tail 200 nextcloud_db
```

## Verificación de mounts
```bash
sudo docker inspect nextcloud_app --format '{{range .Mounts}}{{.Source}} -> {{.Destination}}{{"\n"}}{{end}}'
sudo docker inspect jellyfin      --format '{{range .Mounts}}{{.Source}} -> {{.Destination}}{{"\n"}}{{end}}'
```

## Puertos
```bash
sudo ss -lntp | egrep ':(8080|8096|19999)\b' || true
```
