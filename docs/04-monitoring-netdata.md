# Monitoreo: Netdata (gráfico)

Problema común: descargar HTML por redirect (307) si no usas el host correcto.

Instalación recomendada:
```bash
curl -fsSL https://get.netdata.cloud/kickstart.sh -o /tmp/netdata-kickstart.sh
sudo bash /tmp/netdata-kickstart.sh --stable-channel --disable-telemetry --dont-wait
```

Abrir:
- `http://<IP-LAN>:19999`

Opcional: también puedes servirlo por Tailscale (si quieres):
- `sudo tailscale serve --bg --set-path=/netdata 19999`
