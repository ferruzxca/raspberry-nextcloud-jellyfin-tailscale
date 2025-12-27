# Storage & Permisos

## Reglas
- No meter stacks pesados en microSD.
- Nextcloud necesita escribir como `www-data` (UID 33 en contenedor).
- Jellyfin corre como usuario `nxcloud` (UID 1000), idealmente solo lectura sobre media.

## ACL recomendado
```bash
sudo apt install -y acl
sudo setfacl -R  -m u:33:rwx,u:1000:rx /mnt/disco1/jellyfin/media
sudo setfacl -R -d -m u:33:rwx,u:1000:rx /mnt/disco1/jellyfin/media
```
