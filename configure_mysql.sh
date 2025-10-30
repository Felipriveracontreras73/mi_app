#!/bin/bash

echo "🌱 FLORICOOP - Configuración Automática de MySQL"
echo "==============================================="

# Función para ejecutar comandos con sudo
run_sudo() {
    echo "Ejecutando: $1"
    echo "floricoop2024" | sudo -S $1
}

# Verificar si MySQL está instalado
if ! command -v mysql &> /dev/null; then
    echo "❌ MySQL no está instalado. Instalando..."
    run_sudo "apt update"
    run_sudo "apt install -y mysql-server mysql-client"
    run_sudo "systemctl start mysql"
    run_sudo "systemctl enable mysql"
    echo "✅ MySQL instalado y configurado"
else
    echo "✅ MySQL ya está instalado"
fi

# Configurar MySQL para permitir acceso root
echo "🔧 Configurando acceso root..."
run_sudo "mysql -e \"ALTER USER 'root'@'localhost' IDENTIFIED WITH mysql_native_password BY 'floricoop2024';\""
run_sudo "mysql -e \"FLUSH PRIVILEGES;\""

# Crear base de datos y usuario
echo "🗄️ Creando base de datos y usuario..."
mysql -u root -pfloricoop2024 -e "CREATE DATABASE IF NOT EXISTS floricoop_db CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;" 2>/dev/null
mysql -u root -pfloricoop2024 -e "CREATE USER IF NOT EXISTS 'floricoop_user'@'localhost' IDENTIFIED BY 'floricoop2024';" 2>/dev/null
mysql -u root -pfloricoop2024 -e "GRANT ALL PRIVILEGES ON floricoop_db.* TO 'floricoop_user'@'localhost';" 2>/dev/null
mysql -u root -pfloricoop2024 -e "FLUSH PRIVILEGES;" 2>/dev/null

if [ $? -eq 0 ]; then
    echo "✅ Base de datos y usuario creados"
else
    echo "❌ Error al crear base de datos. Intentando método alternativo..."
    
    # Método alternativo usando expect
    cat > /tmp/mysql_setup.sql << 'EOF'
CREATE DATABASE IF NOT EXISTS floricoop_db CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
CREATE USER IF NOT EXISTS 'floricoop_user'@'localhost' IDENTIFIED BY 'floricoop2024';
GRANT ALL PRIVILEGES ON floricoop_db.* TO 'floricoop_user'@'localhost';
FLUSH PRIVILEGES;
EOF
    
    run_sudo "mysql < /tmp/mysql_setup.sql"
    rm /tmp/mysql_setup.sql
fi

# Importar esquema
echo "📋 Importando esquema..."
mysql -u floricoop_user -pfloricoop2024 floricoop_db < database/schema.sql 2>/dev/null

if [ $? -eq 0 ]; then
    echo "✅ Esquema importado exitosamente"
else
    echo "❌ Error al importar esquema. Intentando con root..."
    mysql -u root -pfloricoop2024 floricoop_db < database/schema.sql
fi

# Verificar instalación
echo "🔍 Verificando instalación..."
mysql -u floricoop_user -pfloricoop2024 -e "USE floricoop_db; SHOW TABLES;" 2>/dev/null

if [ $? -eq 0 ]; then
    echo ""
    echo "🎉 ¡Configuración completada!"
    echo "==============================================="
    echo "Base de datos: floricoop_db"
    echo "Usuario: floricoop_user"
    echo "Contraseña: floricoop2024"
    echo "Host: localhost"
    echo "Puerto: 3306"
    echo ""
    echo "🚀 Ahora puede ejecutar la aplicación:"
    echo "flutter run -d linux"
else
    echo "❌ Error en la verificación. Mostrando estado de MySQL:"
    run_sudo "systemctl status mysql"
fi
