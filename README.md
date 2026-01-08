# StarRupture Dedicated Server - Docker Setup

## 📋 Requisitos

- Docker y Docker Compose instalados
- Kubuntu 25.04/25.10 (tu servidor)
- Puertos UDP 7777 y 27015 abiertos en firewall y router
- Cuenta de Steam (el login anónimo puede no funcionar)
- Mínimo 8GB RAM recomendado
- 20GB+ espacio en disco

## ⚠️ IMPORTANTE - Servidor Experimental

Este servidor dedicado está marcado como **EXPERIMENTAL** por el desarrollador y tiene varios quirks:

1. **Requiere configuración desde el cliente**: No puedes simplemente iniciar el servidor y conectarte. Necesitas usar el menú "Manage Server" desde el juego cliente.
2. **Puede requerir login de Steam**: El login anónimo de SteamCMD puede no funcionar. Puede que necesites usar tu cuenta de Steam.
3. **Proceso de inicio peculiar**: El servidor arranca en estado "Idle" y necesita ser activado manualmente desde el cliente.

## 🚀 Instalación Rápida

### 1. Clonar/Descargar archivos

```bash
# Create directory for the server
mkdir -p ~/starrupture-server
cd ~/starrupture-server

# Copy all files (Dockerfile, docker-compose.yml, start.sh)
# Ensure start.sh has execute permissions
chmod +x start.sh
```

### 2. Configurar docker-compose.yml

Edita `docker-compose.yml` y configura:

```yaml
environment:
  - SERVER_NAME=Tu Nombre de Servidor
  - SERVER_PORT=7777
  - QUERY_PORT=27015
  - MAX_PLAYERS=4
  - SERVER_PASSWORD=  # Opcional
  
  # MUY IMPORTANTE: Puede que necesites tu cuenta Steam
  - STEAM_USER=tu_usuario_steam  # Cambiar de 'anonymous' si falla
  - STEAM_PASS=tu_password_steam
```

### 3. Abrir puertos en firewall

```bash
# UFW (si lo usas)
sudo ufw allow 7777/udp comment 'StarRupture Game'
sudo ufw allow 27015/udp comment 'StarRupture Query'

# Firewalld (si lo usas)
sudo firewall-cmd --permanent --add-port=7777/udp
sudo firewall-cmd --permanent --add-port=27015/udp
sudo firewall-cmd --reload
```

### 4. Build y arrancar

```bash
# Build the Docker image
docker-compose build

# Start the server
docker-compose up -d

# Check logs
docker-compose logs -f
```

## 🎮 Configuración Post-Arranque (CRÍTICO)

El servidor NO funcionará hasta que hagas estos pasos desde el CLIENTE del juego:

### Paso 1: Manage Server

1. Abre StarRupture en tu PC de juego
2. En el menú principal, busca la opción **"Manage Server"**
3. Introduce la IP y puerto de tu servidor: `TU_IP:7777`
4. Establece una contraseña para el servidor
5. Click en **"Start New Game"** o **"Load Save"**

### Paso 2: Join Server

1. Vuelve al menú principal
2. Click en **"Join Game"**
3. Selecciona **"Dedicated Server"**
4. Introduce: `TU_IP:7777`
5. Introduce la contraseña que configuraste
6. ¡Juega!

## 📁 Estructura de Directorios

```
~/starrupture-server/
├── Dockerfile
├── docker-compose.yml
├── start.sh
├── data/                           # Server files (auto-created)
│   ├── StarRuptureServerEOS.exe
│   ├── DSSettings.txt             # Main config file
│   └── Saved/
│       ├── Config/WindowsServer/  # INI configs
│       ├── SaveGames/             # World saves
│       └── Logs/                  # Server logs
└── logs/                          # Mounted logs (for easy access)
```

## ⚙️ Configuración Avanzada

### DSSettings.txt

Este archivo controla el comportamiento de saves:

```json
{
    "SessionName": "My Server",
    "SaveGameInterval": "300",      // Autosave every 5 minutes
    "StartNewGame": "false",        // false to load existing save
    "LoadSavedGame": "true",        // true to load SaveGameName
    "SaveGameName": "AutoSave0.sav"
}
```

### Configuración INI

Los archivos INI están en: `data/Saved/Config/WindowsServer/`

- `Game.ini` - Configuración del juego
- `Engine.ini` - Configuración del motor

## 🔧 Comandos Útiles

```bash
# Ver logs en tiempo real
docker-compose logs -f

# Restart server
docker-compose restart

# Stop server
docker-compose stop

# Update server
docker-compose down
docker-compose pull  # Si usas imagen pre-built
docker-compose up -d

# Acceder al contenedor
docker-compose exec starrupture bash

# Ver estado
docker-compose ps

# Backup de saves
tar -czf backup_$(date +%Y%m%d_%H%M%S).tar.gz data/Saved/SaveGames/
```

## 🐛 Troubleshooting

### Error: "No subscription" en SteamCMD

**Problema**: El AppID 3809400 requiere autenticación.

**Solución**:
1. Edita `docker-compose.yml`
2. Cambia `STEAM_USER` y `STEAM_PASS` a tu cuenta Steam
3. Rebuild: `docker-compose down && docker-compose up -d`

### Error: "Web Remote Call deserialization error"

**Problema**: El servidor está en estado idle y necesita activación.

**Solución**:
1. Usa "Manage Server" desde el cliente
2. Configura contraseña y haz click en "Start New Game"

### El servidor no aparece en la lista

**Problema**: Los servidores dedicados no aparecen en lista pública.

**Solución**:
- Conéctate directamente con IP:Puerto
- Asegúrate que los puertos están abiertos en firewall Y router
- Usa "Join Game" -> "Dedicated Server" -> `IP:7777`

### Server crashes al conectar

**Problema**: Falta Epic Games/EOS integration.

**Solución**:
- Asegúrate que Wine instaló correctamente las dependencies
- Revisa logs: `docker-compose logs | grep -i error`
- Puede requerir instalar EOS SDK manualmente (no confirmado)

### Permission errors en volúmenes

**Problema**: PUID/PGID no coinciden con tu usuario.

**Solución**:
```bash
# Find your user ID
id

# Edit docker-compose.yml y ajusta:
- PUID=TU_UID
- PGID=TU_GID
```

## 📊 Monitoreo

### Portainer

Si tienes Portainer, puedes monitorearlo desde ahí:
- CPU/RAM usage
- Logs en tiempo real
- Console access

### Logs importantes

```bash
# Server startup logs
docker-compose logs | head -n 50

# Wine errors
docker-compose logs | grep -i wine

# Game errors
cat data/Saved/Logs/StarRuptureServer.log
```

## 🔐 Seguridad

1. **No expongas Steam credentials**: Usa variables de entorno o archivos .env
2. **Usa contraseña de servidor**: Configúrala desde "Manage Server"
3. **Firewall**: Solo abre los puertos necesarios
4. **Backups**: Automatiza backups de `data/Saved/SaveGames/`

## 🔄 Actualizaciones

El servidor se actualizará automáticamente en cada restart gracias a SteamCMD:

```bash
docker-compose restart
```

Para actualizaciones del contenedor:

```bash
docker-compose down
docker-compose build --no-cache
docker-compose up -d
```

## 📞 Soporte

- **Steam Discussions**: https://steamcommunity.com/app/1631270/discussions/
- **Official Docs**: https://creepyjar.theymes.com/hc/en/starrupture/
- **Server status**: Check logs con `docker-compose logs`

## 📝 Notas Adicionales

- **Performance**: Wine añade overhead. Considera 8-16GB RAM.
- **Network**: Usa `network_mode: host` si tienes problemas de conectividad.
- **Multiple servers**: Cambia puertos y server name para cada instancia.
- **Mods**: No confirmado si funciona, pero archivos irían en `data/`.

## 🎯 Integración con tu infraestructura

### Traefik (si quieres exponer métricas o admin panel)

Aunque el juego usa UDP, puedes exponer un panel web si el servidor lo soporta:

```yaml
labels:
  - "traefik.enable=true"
  - "traefik.http.routers.starrupture.rule=Host(`starrupture.tu-dominio.com`)"
  - "traefik.http.routers.starrupture.entrypoints=websecure"
```

### Nginx Proxy Manager

Similar a Traefik, solo si hay interfaz web.

### Backups automáticos

```bash
# Add to crontab
0 3 * * * cd ~/starrupture-server && tar -czf backups/backup_$(date +\%Y\%m\%d).tar.gz data/Saved/SaveGames/

# Limpieza de backups antiguos (mantener últimos 7)
0 4 * * * find ~/starrupture-server/backups -name "backup_*.tar.gz" -mtime +7 -delete
```

## 🏆 Checklist de Despliegue

- [ ] Docker y Docker Compose instalados
- [ ] Archivos copiados (Dockerfile, docker-compose.yml, start.sh)
- [ ] docker-compose.yml configurado (nombre, puertos, credentials)
- [ ] Puertos abiertos en firewall (7777, 27015 UDP)
- [ ] Puertos forward en router
- [ ] Build completado: `docker-compose build`
- [ ] Servidor arrancado: `docker-compose up -d`
- [ ] Logs revisados: `docker-compose logs`
- [ ] Manage Server desde cliente (configurar password)
- [ ] Start New Game desde cliente
- [ ] Conectado exitosamente desde cliente
- [ ] Backup configurado

¡Listo! 🎮
