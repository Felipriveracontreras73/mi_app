#!/bin/bash

echo "🌱 FLORICOOP - Configuración de MySQL"
echo "====================================="

# Verificar si MySQL está instalado
if ! command -v mysql &> /dev/null; then
    echo "❌ MySQL no está instalado. Instalando..."
    sudo apt update
    sudo apt install -y mysql-server mysql-client
    sudo systemctl start mysql
    sudo systemctl enable mysql
    echo "✅ MySQL instalado y configurado"
else
    echo "✅ MySQL ya está instalado"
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
    echo "mysql -u root -p"
    echo "CREATE DATABASE floricoop_db;"
    echo "CREATE USER 'floricoop_user'@'localhost' IDENTIFIED BY 'floricoop2024';"
    echo "GRANT ALL PRIVILEGES ON floricoop_db.* TO 'floricoop_user'@'localhost';"
    echo "FLUSH PRIVILEGES;"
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

# Verificar instalación
echo "🔍 Verificando instalación..."
mysql -u floricoop_user -pfloricoop2024 -e "USE floricoop_db; SHOW TABLES;"

if [ $? -eq 0 ]; then
    echo ""
    echo "🎉 ¡Configuración completada!"
    echo "====================================="
    echo "Base de datos: floricoop_db"
    echo "Usuario: floricoop_user"
    echo "Contraseña: floricoop2024"
    echo ""
    echo "🚀 Ahora puede ejecutar la aplicación:"
    echo "flutter run -d linux"
else
    echo "❌ Error en la verificación"
    exit 1
fi
