# Tailscale Serve: rutas y HTTPS

Ejemplo final deseado:

- `https://<host>.tail*.ts.net/` → Nextcloud (127.0.0.1:8080)
- `https://<host>.tail*.ts.net/jellyfin` → Jellyfin (127.0.0.1:8096)

Comandos:

```bash
sudo tailscale serve reset
sudo tailscale serve --bg 8080
sudo tailscale serve --bg --set-path=/jellyfin 8096
tailscale serve status
```

Notas:
- Si Jellyfin no está configurado con `Base URL=/jellyfin`, se rompe por redirecciones.
- Para “puerto extra” (fallback): `sudo tailscale serve --https=8443 --bg 8096`
