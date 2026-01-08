# Guía Rápida de Instalación - StarRupture Server

## 🚀 Instalación Express (5 minutos)

### 1. Copiar archivos al servidor

```bash
# En tu servidor Kubuntu
mkdir -p ~/starrupture-server
cd ~/starrupture-server

# Copia todos los archivos aquí
# (Dockerfile, docker-compose.yml, start.sh, manage.sh, install.sh, .env.example)
```

### 2. Ejecutar instalador

```bash
chmod +x install.sh
./install.sh
```

El instalador te preguntará:
- Nombre del servidor
- Puertos (deja por defecto: 7777, 27015)
- Max jugadores (4 por defecto)
- Credenciales Steam (¡probablemente necesites tu cuenta!)

### 3. Abrir puertos en router

Accede a tu router y forward estos puertos UDP a la IP de tu servidor:
- 7777 (juego)
- 27015 (query)

### 4. Configurar desde el cliente ⚠️ CRÍTICO

**EL SERVIDOR NO FUNCIONA HASTA QUE HAGAS ESTO:**

1. Abre StarRupture en tu PC
2. Menú Principal → **"Manage Server"**
3. Introduce: `TU_IP_PUBLICA:7777`
4. Set password
5. Click **"Start New Game"**

### 5. Conectarse

1. Menú Principal → **"Join Game"**
2. **"Dedicated Server"**
3. `TU_IP_PUBLICA:7777`
4. Introduce password
5. ¡Juega!

## 🔧 Gestión Rápida

```bash
./manage.sh start    # Arrancar servidor
./manage.sh stop     # Parar servidor
./manage.sh logs     # Ver logs
./manage.sh status   # Estado y recursos
./manage.sh backup   # Backup de saves
./manage.sh restart  # Reiniciar
```

## ⚠️ Problemas Comunes

### "No subscription" error
→ Edita `docker-compose.yml` y pon tu usuario/password de Steam

### No puedo conectar
→ Verifica:
- Firewall: `sudo ufw status`
- Router: ¿Ports forward configurado?
- ¿Hiciste el setup desde "Manage Server"?

### Server crashes
→ Revisa logs: `./manage.sh logs`
→ Puede que necesite más RAM (8GB mínimo)

## 📊 Integración con tu Server

Ya que tienes Portainer:
1. El contenedor aparecerá en Portainer automáticamente
2. Puedes monitorearlo desde ahí
3. Ver logs en tiempo real
4. Stats de CPU/RAM

## 🔄 Actualizaciones

```bash
./manage.sh update
```

Esto:
- Para el servidor
- Descarga última versión con SteamCMD
- Reinicia el servidor

## 💾 Backups Automáticos

Añade a tu crontab:

```bash
crontab -e

# Backup diario a las 3 AM
0 3 * * * cd ~/starrupture-server && ./manage.sh backup

# Limpiar backups antiguos (>7 días)
0 4 * * * find ~/starrupture-server/backups -name "*.tar.gz" -mtime +7 -delete
```

## 🎯 Checklist

- [ ] Docker instalado
- [ ] Archivos copiados
- [ ] `./install.sh` ejecutado
- [ ] Puertos abiertos en firewall
- [ ] Puertos forward en router
- [ ] Server arrancado: `./manage.sh start`
- [ ] Configurado desde cliente ("Manage Server")
- [ ] Conectado exitosamente

## 📞 Si algo falla

1. Revisa logs: `./manage.sh logs`
2. Verifica estado: `./manage.sh status`
3. Comprueba puertos: `./manage.sh ports`
4. Rebuild si es necesario: `./manage.sh rebuild`

¡Éxito! 🎮
