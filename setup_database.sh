#!/bin/bash

echo "🌱 FLORICOOP - Configuración Rápida de Base de Datos"
echo "=================================================="

# Verificar si MariaDB está instalado
if ! command -v mysql &> /dev/null; then
    echo "❌ MariaDB no está instalado. Instalando..."
    sudo apt update
    sudo apt install -y mariadb-server mariadb-client
    sudo systemctl start mariadb
    sudo systemctl enable mariadb
    echo "✅ MariaDB instalado y configurado"
else
    echo "✅ MariaDB ya está instalado"
fi

# Crear base de datos y usuario
echo "🗄️ Configurando base de datos..."
mysql -u root << EOF
CREATE DATABASE IF NOT EXISTS floricoop_db CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
CREATE USER IF NOT EXISTS 'floricoop_user'@'localhost' IDENTIFIED BY 'floricoop2024';
GRANT ALL PRIVILEGES ON floricoop_db.* TO 'floricoop_user'@'localhost';
FLUSH PRIVILEGES;
EOF

if [ $? -eq 0 ]; then
    echo "✅ Base de datos y usuario creados"
else
    echo "❌ Error al crear base de datos. Ejecute manualmente:"
    echo "mysql -u root -p < database/schema.sql"
    exit 1
fi

# Importar esquema
echo "📋 Importando esquema..."
mysql -u floricoop_user -pfloricoop2024 floricoop_db < database/schema.sql

if [ $? -eq 0 ]; then
    echo "✅ Esquema importado exitosamente"
else
    echo "❌ Error al importar esquema"
    exit 1
fi

echo ""
echo "🎉 ¡Configuración completada!"
echo "=================================================="
echo "Base de datos: floricoop_db"
echo "Usuario: floricoop_user"
echo "Contraseña: floricoop2024"
echo ""
echo "🚀 Ahora puede ejecutar la aplicación:"
echo "flutter run -d linux"
