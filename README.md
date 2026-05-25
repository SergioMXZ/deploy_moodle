# Moodle Docker Deploy

Deploy de Moodle con imagen propia (sin Bitnami) usando Docker Compose.

## Estructura

```
.
├── Dockerfile          # Imagen propia: PHP 8.2 + Apache + Moodle 4.5
├── entrypoint.sh       # Script de inicio (cron + apache)
├── docker-compose.yml  # Dos servicios: moodle + mariadb
├── .env                # Variables de entorno (passwords, URL)
└── README.md
```

## Pasos para deployar

### 1. Editar el `.env`

Cambia las passwords y pon tu subdominio real:

```env
MYSQL_ROOT_PASSWORD=tu_password_segura
MYSQL_DATABASE=moodle
MYSQL_USER=moodle
MYSQL_PASSWORD=otra_password_segura
MOODLE_URL=https://moodle.tudominio.com
```

### 2. Construir y levantar

```bash
docker compose up -d --build
```

La primera vez tarda porque clona Moodle desde GitHub y compila las extensiones PHP.

### 3. Configurar Nginx (en tu host)

Tu Nginx ya apunta al subdominio. Solo asegurate de que haga proxy al puerto 8080:

```nginx
server {
    listen 80;
    server_name moodle.tudominio.com;

    location / {
        proxy_pass http://127.0.0.1:8080;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
    }
}
```

(Cloudflare se encarga del SSL, o si usas Nginx Proxy Manager ya lo tienes con el puerto 8080)

### 4. Instalar Moodle

Entra a `https://moodle.tudominio.com` y sigue el wizard de instalacion:

- **Tipo de DB:** MariaDB (mysqli)
- **Host de DB:** `db`
- **Nombre de DB:** `moodle`
- **Usuario DB:** `moodle`
- **Password DB:** la que pusiste en `.env`
- **Directorio de datos:** `/var/moodledata`

### 5. Verificar que todo corre

```bash
docker compose ps
docker compose logs -f moodle
```

## Notas

- El cron de Moodle ya esta configurado para correr cada minuto dentro del contenedor.
- Los datos persisten en volumes de Docker (`moodledata`, `moodle_html`, `db_data`).
- Si necesitas entrar al contenedor: `docker compose exec moodle bash`
- Para parar todo: `docker compose down`
- Para borrar todo (incluyendo datos): `docker compose down -v`
