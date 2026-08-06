# Scorely - Instalación y ejecución en Windows

## 1. Descripción del proyecto

Scorely es un sistema web para la gestión de torneos deportivos. Incluye administración de usuarios, equipos, jugadores, deportes, torneos, inscripciones, nóminas, pagos, partidos, resultados, premios, reportes y auditoría.

El sistema utiliza:

- Python y FastAPI para el backend.
- React y Vite para el frontend.
- PostgreSQL para la base de datos.
- JWT para autenticación.
- PowerShell para la ejecución de comandos en Windows.

## 2. Estructura principal

```text
sistema-torneos-deportivos/
├── backend/
├── frontend/
├── database/
│   └── export\sistema_torneos_db_completa.sql
├── README_WSL.md
└── README_WINDOWS.md
```

## 3. Requisitos

Instalar:

- Windows 10 o Windows 11.
- Python 3.12.
- Node.js LTS.
- PostgreSQL 18.
- Git.
- Visual Studio Code, opcional.
- DBeaver, opcional.

La versión de PostgreSQL utilizada para restaurar el respaldo debe ser igual o superior a la versión usada para generarlo.

## 4. Verificar las herramientas

Abrir PowerShell y ejecutar:

```powershell
python --version
```

También puede utilizarse:

```powershell
py --version
```

Verificar Node.js:

```powershell
node --version
npm --version
```

Verificar Git:

```powershell
git --version
```

Verificar PostgreSQL 18:

```powershell
& "C:\Program Files\PostgreSQL\18\bin\psql.exe" --version
```

## 5. Ubicar el proyecto

Ingresar a la carpeta del proyecto:

```powershell
cd "C:\ruta\al\sistema-torneos-deportivos"
```

Comprobar el contenido:

```powershell
Get-ChildItem
```

Deben aparecer:

```text
backend
frontend
database
```

## 6. Comprobar el servicio PostgreSQL

Ejecutar:

```powershell
Get-Service *postgres*
```

El estado debe ser:

```text
Running
```

Para iniciar el servicio:

```powershell
Start-Service postgresql-x64-18
```

El nombre puede variar según la instalación.

También puede iniciarse desde:

```text
Servicios de Windows
```

Buscando:

```text
postgresql-x64-18
```

## 7. Definir la ruta de PostgreSQL

En PowerShell ejecutar:

```powershell
$PG_BIN = "C:\Program Files\PostgreSQL\18\bin"
```

Comprobar:

```powershell
& "$PG_BIN\psql.exe" --version
```

## 8. Crear la base de datos como administrador

La cuenta técnica de FastAPI no debe ser propietaria de la base ni de sus objetos. La restauración se realiza con `postgres` y, después, se conceden únicamente los privilegios definidos por el proyecto.

Para una instalación limpia puede eliminarse una base anterior. Este comando borra todos sus datos:

```powershell
& "$PG_BIN\dropdb.exe" `
  -U postgres `
  -h localhost `
  -p 5432 `
  --if-exists `
  sistema_torneos_db
```

Crear la base de datos administrada por PostgreSQL:

```powershell
& "$PG_BIN\createdb.exe" `
  -U postgres `
  -h localhost `
  -p 5432 `
  sistema_torneos_db
```

## 9. Importar el script SQL completo

El archivo SQL se encuentra en:

```text
database\export\sistema_torneos_db_completa.sql
```

Desde la raíz del proyecto ejecutar como `postgres`:

```powershell
& "$PG_BIN\psql.exe" `
  -U postgres `
  -h localhost `
  -p 5432 `
  -d sistema_torneos_db `
  -W `
  -v ON_ERROR_STOP=1 `
  -f ".\database\export\sistema_torneos_db_completa.sql"
```

El archivo es un script SQL plano; se restaura con `psql`, no con `pg_restore`. Una importación correcta muestra instrucciones como `CREATE SCHEMA`, `CREATE TABLE`, `CREATE FUNCTION`, `CREATE PROCEDURE`, `CREATE TRIGGER` y `COPY`.

## 10. Crear la cuenta técnica y aplicar privilegios

Después de importar la base, ejecutar el script DCL como `postgres`:

```powershell
& "$PG_BIN\psql.exe" `
  -U postgres `
  -h localhost `
  -p 5432 `
  -d sistema_torneos_db `
  -W `
  -v ON_ERROR_STOP=1 `
  -f ".\database\08_roles\01_roles_privilegios.sql"
```

El script solicitará claves para `usuario_fastapi`, `usr_scorely_consulta` y `usr_scorely_auditor`. La clave de `usuario_fastapi` debe colocarse posteriormente en `backend\.env`.

Verificar los privilegios:

```powershell
& "$PG_BIN\psql.exe" `
  -U postgres `
  -h localhost `
  -p 5432 `
  -d sistema_torneos_db `
  -W `
  -v ON_ERROR_STOP=1 `
  -f ".\database\08_roles\02_verificar_privilegios.sql"
```

## 11. Verificar la instalación

Probar la cuenta usada por FastAPI:

```powershell
& "$PG_BIN\psql.exe" `
  -U usuario_fastapi `
  -h localhost `
  -p 5432 `
  -d sistema_torneos_db `
  -W `
  -c "SELECT CURRENT_DATABASE(), CURRENT_USER;"
```

Comprobar los esquemas y la cantidad de objetos desde pgAdmin o con `psql`:

```powershell
& "$PG_BIN\psql.exe" `
  -U usuario_fastapi `
  -h localhost `
  -p 5432 `
  -d sistema_torneos_db `
  -W `
  -c "\dn"
```

## 12. Configurar el backend

Ingresar al backend:

```powershell
cd backend
```

Crear el entorno virtual:

```powershell
py -3.12 -m venv venv
```

Si Python está configurado directamente:

```powershell
python -m venv venv
```

Permitir temporalmente la ejecución de scripts de PowerShell:

```powershell
Set-ExecutionPolicy `
  -Scope Process `
  -ExecutionPolicy Bypass
```

Activar el entorno virtual:

```powershell
.\venv\Scripts\Activate.ps1
```

Actualizar pip:

```powershell
python -m pip install --upgrade pip
```

Instalar dependencias:

```powershell
pip install -r requirements.txt
```

Copiar las variables de entorno:

```powershell
Copy-Item .env.example .env -Force
```

Abrir el archivo:

```powershell
notepad .env
```

Configurar:

```env
APP_NAME=Sistema de Gestion de Torneos
APP_ENV=development
APP_HOST=127.0.0.1
APP_PORT=8000

DB_HOST=localhost
DB_PORT=5432
DB_NAME=sistema_torneos_db
DB_USER=usuario_fastapi
DB_PASSWORD=CAMBIAR_ESTA_CONTRASENA

DB_POOL_MIN_SIZE=1
DB_POOL_MAX_SIZE=10
DB_POOL_TIMEOUT=10

JWT_SECRET=GENERAR_UNA_CLAVE_SECRETA_LARGA
JWT_ALGORITHM=HS256
JWT_EXPIRE_MINUTES=120

FRONTEND_ORIGINS=http://localhost:5173,http://127.0.0.1:5173
```

La contraseña debe coincidir con la utilizada al crear el rol de PostgreSQL.

No se debe compartir el archivo `.env` con contraseñas reales.

## 13. Ejecutar el backend

Con el entorno virtual activo ejecutar:

```powershell
uvicorn app.main:app --reload --host 127.0.0.1 --port 8000
```

El backend estará disponible en:

```text
http://127.0.0.1:8000
```

Swagger estará disponible en:

```text
http://127.0.0.1:8000/docs
```

Para detenerlo:

```text
Ctrl + C
```

## 14. Configurar el frontend

Abrir una nueva ventana de PowerShell.

Ingresar al frontend:

```powershell
cd "C:\ruta\al\sistema-torneos-deportivos\frontend"
```

Instalar dependencias:

```powershell
npm install
```

Crear el archivo `.env`:

```powershell
@"
VITE_API_URL=http://127.0.0.1:8000
VITE_USE_MOCKS=false
"@ | Set-Content .env
```

También puede copiarse desde un archivo de ejemplo:

```powershell
Copy-Item .env.example .env -Force
```

## 15. Ejecutar el frontend

Ejecutar:

```powershell
npm run dev
```

La aplicación estará disponible en:

```text
http://localhost:5173
```

Para detenerla:

```text
Ctrl + C
```

## 16. Orden de ejecución

### Servicio PostgreSQL

Comprobar:

```powershell
Get-Service *postgres*
```

### Terminal 1: Backend

```powershell
cd backend
Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass
.\venv\Scripts\Activate.ps1
uvicorn app.main:app --reload --host 127.0.0.1 --port 8000
```

### Terminal 2: Frontend

```powershell
cd frontend
npm run dev
```

## 17. Direcciones principales

| Servicio | Dirección |
|---|---|
| Frontend | `http://localhost:5173` |
| Backend | `http://127.0.0.1:8000` |
| Swagger | `http://127.0.0.1:8000/docs` |
| PostgreSQL | `localhost:5432` |

## 18. Exportar nuevamente la base de datos

Para generar un dump SQL completo desde PowerShell:

```powershell
& "$PG_BIN\pg_dump.exe" `
  -U postgres `
  -h localhost `
  -p 5432 `
  -d sistema_torneos_db `
  -W `
  -Fp `
  --no-owner `
  --no-privileges `
  -f ".\database\export\sistema_torneos_db_completa.sql"
```

El parámetro:

```text
-Fp
```

genera un respaldo SQL plano que posteriormente se importa con `psql`.

Comprobar el archivo:

```powershell
Get-Item .\database\export\sistema_torneos_db_completa.sql
```

## 19. Comprimir el código fuente

Desde la raíz del proyecto puede utilizarse:

```powershell
Compress-Archive `
  -Path backend,frontend,database,docs,README_WSL.md,README_WINDOWS.md `
  -DestinationPath Scorely_Codigo_Fuente.zip `
  -Force
```

Antes de comprimir deben eliminarse o excluirse:

```text
frontend\node_modules
frontend\dist
backend\venv
backend\.venv
backend\__pycache__
backend\.env
frontend\.env
.git
```

Una alternativa más segura es copiar únicamente las carpetas necesarias a una carpeta limpia y comprimir esa copia.

## 20. Problemas frecuentes

### PowerShell no permite activar el entorno

Ejecutar:

```powershell
Set-ExecutionPolicy `
  -Scope Process `
  -ExecutionPolicy Bypass
```

Después:

```powershell
.\venv\Scripts\Activate.ps1
```

### psql no se reconoce

Utilizar la ruta completa:

```powershell
& "C:\Program Files\PostgreSQL\18\bin\psql.exe" --version
```

### PostgreSQL no está iniciado

Ejecutar PowerShell como administrador:

```powershell
Start-Service postgresql-x64-18
```

### Puerto diferente a 5432

Comprobar:

```powershell
Get-NetTCPConnection `
  -State Listen `
  -ErrorAction SilentlyContinue |
Where-Object {
  $_.LocalPort -eq 5432 -or
  $_.LocalPort -eq 5433
}
```

Actualizar el archivo:

```text
backend\.env
```

Por ejemplo:

```env
DB_PORT=5433
```

### Error de contraseña

Ingresar como administrador:

```powershell
& "$PG_BIN\psql.exe" `
  -U postgres `
  -h localhost `
  -p 5432 `
  -d postgres
```

Cambiar la contraseña:

```sql
ALTER ROLE usuario_fastapi
WITH PASSWORD 'NUEVA_CONTRASENA';
```

Salir:

```sql
\q
```

Actualizar también:

```env
DB_PASSWORD=NUEVA_CONTRASENA
```

### Error durante la importación

Eliminar y recrear la base de datos:

```powershell
& "$PG_BIN\dropdb.exe" `
  -U postgres `
  -h localhost `
  -p 5432 `
  --if-exists `
  sistema_torneos_db

& "$PG_BIN\createdb.exe" `
  -U postgres `
  -h localhost `
  -p 5432 `
  sistema_torneos_db
```

Volver a importar:

```powershell
& "$PG_BIN\psql.exe" `
  -U postgres `
  -h localhost `
  -p 5432 `
  -d sistema_torneos_db `
  -W `
  -v ON_ERROR_STOP=1 `
  -f ".\database\export\sistema_torneos_db_completa.sql"

& "$PG_BIN\psql.exe" `
  -U postgres `
  -h localhost `
  -p 5432 `
  -d sistema_torneos_db `
  -W `
  -v ON_ERROR_STOP=1 `
  -f ".\database\08_roles\01_roles_privilegios.sql"
```

### El frontend muestra datos simulados

Verificar:

```env
VITE_USE_MOCKS=false
```

Reiniciar:

```powershell
npm run dev
```

### El backend no conecta con PostgreSQL

Comprobar:

```env
DB_HOST=localhost
DB_PORT=5432
DB_NAME=sistema_torneos_db
DB_USER=usuario_fastapi
DB_PASSWORD=CAMBIAR_ESTA_CONTRASENA
```

Probar la conexión directamente:

```powershell
& "$PG_BIN\psql.exe" `
  -U usuario_fastapi `
  -h localhost `
  -p 5432 `
  -d sistema_torneos_db `
  -W `
  -c "SELECT CURRENT_DATABASE(), CURRENT_USER;"
```

## 21. Consideraciones de seguridad

- No subir archivos `.env` con contraseñas reales.
- Compartir solamente `.env.example`.
- No incluir `venv` ni `node_modules`.
- No almacenar contraseñas en texto plano.
- Utilizar una clave JWT extensa.
- Mantener PostgreSQL restringido a conexiones necesarias.
- Compartir la carpeta de Google Drive con permiso de lector.
- El Laboratorio SQL debe estar disponible únicamente para el rol Administrador.