#!/bin/bash

echo "🌱 FLORICOOP - Instalación del Backend"
echo "====================================="

# Verificar si Node.js está instalado
if ! command -v node &> /dev/null; then
    echo "❌ Node.js no está instalado. Instalando..."
    curl -fsSL https://deb.nodesource.com/setup_18.x | sudo -E bash -
    sudo apt-get install -y nodejs
    echo "✅ Node.js instalado"
else
    echo "✅ Node.js ya está instalado: $(node --version)"
fi

# Verificar si npm está instalado
if ! command -v npm &> /dev/null; then
    echo "❌ npm no está instalado. Instalando..."
    sudo apt-get install -y npm
    echo "✅ npm instalado"
else
    echo "✅ npm ya está instalado: $(npm --version)"
fi

# Instalar dependencias
echo "📦 Instalando dependencias..."
npm install

if [ $? -eq 0 ]; then
    echo "✅ Dependencias instaladas correctamente"
else
    echo "❌ Error al instalar dependencias"
    exit 1
fi

# Crear archivo .env
echo "⚙️ Configurando variables de entorno..."
cat > .env << 'EOF'
# Configuración del servidor
PORT=3000
NODE_ENV=development
FRONTEND_URL=http://localhost:3000

# Configuración de la base de datos
DB_HOST=localhost
DB_PORT=3306
DB_USER=floricoop_user
DB_PASSWORD=floricoop2024
DB_NAME=floricoop_db

# Configuración JWT
JWT_SECRET=floricoop_super_secret_key_2024
JWT_EXPIRES_IN=24h

# Configuración de la aplicación
APP_NAME=FLORICOOP
APP_VERSION=1.0.0
APP_DESCRIPTION=Sistema de Gestión Cooperativa Agropecuaria

# Configuración de archivos
UPLOAD_DIR=uploads
MAX_FILE_SIZE=10485760

# Configuración de notificaciones
NOTIFICATION_EMAIL=admin@floricoop.com
NOTIFICATION_PHONE=+1234567890

# Configuración de reportes
REPORTS_DIR=reports
EXPORT_FORMATS=pdf,excel,csv
EOF

echo "✅ Archivo .env creado"

# Crear directorios necesarios
echo "📁 Creando directorios necesarios..."
mkdir -p uploads
mkdir -p reports
mkdir -p logs

echo "✅ Directorios creados"

# Verificar conexión a la base de datos
echo "🔍 Verificando conexión a la base de datos..."
node -e "
const { testConnection } = require('./config/database');
testConnection().then(success => {
  if (success) {
    console.log('✅ Conexión a la base de datos verificada');
    process.exit(0);
  } else {
    console.log('❌ Error al conectar con la base de datos');
    process.exit(1);
  }
});
"

if [ $? -eq 0 ]; then
    echo ""
    echo "🎉 ¡Backend instalado exitosamente!"
    echo "====================================="
    echo "Para iniciar el servidor:"
    echo "  npm start          # Modo producción"
    echo "  npm run dev        # Modo desarrollo"
    echo ""
    echo "El servidor estará disponible en:"
    echo "  http://localhost:3000"
    echo ""
    echo "Endpoints principales:"
    echo "  POST /api/auth/login     # Login"
    echo "  GET  /api/health         # Health check"
    echo "  GET  /api/harvests       # Cosechas"
    echo "  GET  /api/sales          # Ventas"
    echo "  GET  /api/inventory      # Inventario"
    echo "  GET  /api/reports        # Reportes"
    echo ""
    echo "🚀 Para iniciar ahora: npm start"
else
    echo "❌ Error en la verificación de la base de datos"
    echo "Asegúrate de que MySQL esté ejecutándose y la base de datos esté configurada"
    exit 1
fi
