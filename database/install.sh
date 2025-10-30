#!/bin/bash

# =====================================================
# FLORICOOP - Script de Instalación de Base de Datos
# =====================================================

echo "🌱 FLORICOOP - Instalación de Base de Datos MariaDB"
echo "=================================================="

# Verificar si MariaDB está instalado
if ! command -v mysql &> /dev/null; then
    echo "❌ MariaDB no está instalado. Instalando..."
    
    # Detectar distribución de Linux
    if [ -f /etc/debian_version ]; then
        # Debian/Ubuntu
        sudo apt update
        sudo apt install -y mariadb-server mariadb-client
    elif [ -f /etc/redhat-release ]; then
        # Red Hat/CentOS/Fedora
        sudo yum install -y mariadb-server mariadb
        sudo systemctl start mariadb
        sudo systemctl enable mariadb
    else
        echo "❌ Distribución no soportada. Instale MariaDB manualmente."
        exit 1
    fi
else
    echo "✅ MariaDB ya está instalado"
fi

# Iniciar servicio MariaDB
echo "🔄 Iniciando servicio MariaDB..."
sudo systemctl start mariadb
sudo systemctl enable mariadb

# Verificar estado del servicio
if sudo systemctl is-active --quiet mariadb; then
    echo "✅ Servicio MariaDB está ejecutándose"
else
    echo "❌ Error al iniciar MariaDB"
    exit 1
fi

# Configurar seguridad inicial
echo "🔐 Configurando seguridad de MariaDB..."
echo "Por favor, siga las instrucciones para configurar la contraseña del root:"
sudo mysql_secure_installation

# Crear base de datos y usuario
echo "🗄️ Creando base de datos y usuario..."
read -p "Ingrese la contraseña del root de MariaDB: " -s root_password
echo

# Crear usuario para la aplicación
mysql -u root -p$root_password << EOF
CREATE DATABASE IF NOT EXISTS floricoop_db CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
CREATE USER IF NOT EXISTS 'floricoop_user'@'localhost' IDENTIFIED BY 'floricoop2024';
GRANT ALL PRIVILEGES ON floricoop_db.* TO 'floricoop_user'@'localhost';
FLUSH PRIVILEGES;
EOF

if [ $? -eq 0 ]; then
    echo "✅ Base de datos y usuario creados exitosamente"
else
    echo "❌ Error al crear base de datos y usuario"
    exit 1
fi

# Importar esquema
echo "📋 Importando esquema de base de datos..."
mysql -u floricoop_user -pfloricoop2024 floricoop_db < schema.sql

if [ $? -eq 0 ]; then
    echo "✅ Esquema importado exitosamente"
else
    echo "❌ Error al importar esquema"
    exit 1
fi

# Crear archivo de configuración
echo "⚙️ Creando archivo de configuración..."
cat > ../lib/config/database_config.dart << 'EOF'
class DatabaseConfig {
  static const String host = 'localhost';
  static const int port = 3306;
  static const String database = 'floricoop_db';
  static const String username = 'floricoop_user';
  static const String password = 'floricoop2024';
  
  static String get connectionString => 
      'mysql://$username:$password@$host:$port/$database';
}
EOF

echo "✅ Archivo de configuración creado"

# Verificar conexión
echo "🔍 Verificando conexión a la base de datos..."
mysql -u floricoop_user -pfloricoop2024 -e "USE floricoop_db; SELECT COUNT(*) as total_usuarios FROM usuarios;" 2>/dev/null

if [ $? -eq 0 ]; then
    echo "✅ Conexión verificada exitosamente"
    echo ""
    echo "🎉 ¡Instalación completada!"
    echo "=================================================="
    echo "Base de datos: floricoop_db"
    echo "Usuario: floricoop_user"
    echo "Contraseña: floricoop2024"
    echo "Host: localhost"
    echo "Puerto: 3306"
    echo ""
    echo "📝 Próximos pasos:"
    echo "1. Instalar dependencias de Flutter: flutter pub get"
    echo "2. Agregar dependencias de base de datos al pubspec.yaml"
    echo "3. Configurar la conexión en la aplicación"
    echo ""
else
    echo "❌ Error al verificar conexión"
    exit 1
fi
