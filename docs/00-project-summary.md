# Resumen del proyecto

Este repo documenta el stack final:
- Nextcloud en Docker con MariaDB
- Jellyfin en Docker
- Persistencia completa en HDD (no microSD)
- Acceso remoto seguro gratis con Tailscale (HTTPS) usando Serve
- Integración: Nextcloud administra subida de archivos; Jellyfin consume bibliotecas desde el mismo path

La carpeta `compose/` trae docker-compose listos (requieren .env para secrets).
