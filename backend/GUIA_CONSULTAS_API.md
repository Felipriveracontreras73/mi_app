# 🌱 GUÍA DE CONSULTAS API - FLORICOOP

Esta guía contiene ejemplos de todas las consultas que puedes hacer a la API para las pruebas en **Postman** o **ApiDog**.

## 📋 CONFIGURACIÓN INICIAL

### Base URL
```
http://localhost:3000/api
```

### Variables para Postman
Si usas Postman, crea estas variables en tu entorno:
- `base_url`: `http://localhost:3000/api`
- `token`: (se llenará después del login)

---

## 🔐 AUTENTICACIÓN

### 1. LOGIN (POST)
**Endpoint:** `POST /api/auth/login`

**Headers:**
```
Content-Type: application/json
```

**Body (JSON):**
```json
{
  "email": "admin@floricoop.com",
  "password": "floricoop2024"
}
```

**Respuesta exitosa (200):**
```json
{
  "success": true,
  "message": "Login exitoso",
  "data": {
    "user": {
      "id": 1,
      "nombre": "María González",
      "email": "admin@floricoop.com",
      "rol": "administrador"
    },
    "token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
    "expiresIn": "24h"
  }
}
```

**⚠️ IMPORTANTE:** Copia el `token` de la respuesta y úsalo en los headers de las siguientes peticiones.

---

## 👥 USUARIOS (GET, POST, PUT, DELETE)

### 2. OBTENER TODOS LOS USUARIOS (GET)
**Endpoint:** `GET /api/users`

**Headers:**
```
Authorization: Bearer TU_TOKEN_AQUI
Content-Type: application/json
```

**Query Parameters (opcionales):**
- `page`: 1
- `limit`: 50
- `rol`: administrador|presidente|socio
- `activo`: true|false

**URL completa:**
```
GET http://localhost:3000/api/users?page=1&limit=10&rol=administrador
```

---

### 3. OBTENER UN USUARIO POR ID (GET)
**Endpoint:** `GET /api/users/:id`

**Ejemplo:**
```
GET http://localhost:3000/api/users/1
```

**Headers:**
```
Authorization: Bearer TU_TOKEN_AQUI
```

---

### 4. CREAR USUARIO (POST)
**Endpoint:** `POST /api/users`

**Body (JSON):**
```json
{
  "nombre": "Juan Pérez",
  "email": "juan@floricoop.com",
  "password": "password123",
  "rol": "socio",
  "socio_id": "SOC001"
}
```

**Respuesta exitosa (201):**
```json
{
  "success": true,
  "message": "Usuario creado exitosamente",
  "data": {
    "id": 5,
    "nombre": "Juan Pérez",
    "email": "juan@floricoop.com",
    "rol": "socio"
  }
}
```

---

### 5. ACTUALIZAR USUARIO (PUT)
**Endpoint:** `PUT /api/users/:id`

**Body (JSON):**
```json
{
  "nombre": "Juan Carlos Pérez",
  "email": "juancarlos@floricoop.com"
}
```

**Ejemplo:**
```
PUT http://localhost:3000/api/users/5
```

---

### 6. ELIMINAR/DESACTIVAR USUARIO (DELETE)
**Endpoint:** `DELETE /api/users/:id`

**Ejemplo:**
```
DELETE http://localhost:3000/api/users/5
```

**Respuesta exitosa (200):**
```json
{
  "success": true,
  "message": "Usuario desactivado exitosamente"
}
```

---

## 🌾 COSECHAS (GET, POST, PUT, DELETE)

### 7. OBTENER TODAS LAS COSECHAS (GET)
**Endpoint:** `GET /api/harvests`

**Query Parameters (opcionales):**
- `socio_id`: SOC001
- `start_date`: 2024-01-01
- `end_date`: 2024-12-31
- `categoria`: 1
- `tipo_cultivo`: 1
- `page`: 1
- `limit`: 50

**URL completa:**
```
GET http://localhost:3000/api/harvests?socio_id=SOC001&start_date=2024-01-01&end_date=2024-12-31
```

---

### 8. OBTENER COSECHA POR ID (GET)
**Endpoint:** `GET /api/harvests/:id`

**Ejemplo:**
```
GET http://localhost:3000/api/harvests/1
```

---

### 9. CREAR COSECHA (POST)
**Endpoint:** `POST /api/harvests`

**Body (JSON):**
```json
{
  "socio_id": "SOC001",
  "tipo_cultivo_id": 1,
  "categoria_id": 1,
  "cantidad": 150.50,
  "unidad": "kg",
  "fecha_cosecha": "2024-03-15",
  "dia_semana": "viernes",
  "calidad": "buena",
  "observaciones": "Cosecha de calidad estándar"
}
```

**Respuesta exitosa (201):**
```json
{
  "success": true,
  "message": "Cosecha registrada exitosamente",
  "data": {
    "id": 10,
    "socio_id": "SOC001",
    "tipo_cultivo_id": 1,
    "cantidad": 150.50,
    "fecha_cosecha": "2024-03-15"
  }
}
```

**❌ Error de validación (400):**
```json
{
  "error": "Datos inválidos",
  "details": [
    {
      "msg": "Invalid value",
      "param": "fecha_cosecha",
      "location": "body"
    }
  ]
}
```

---

### 10. ACTUALIZAR COSECHA (PUT)
**Endpoint:** `PUT /api/harvests/:id`

**Body (JSON):**
```json
{
  "cantidad": 200.00,
  "calidad": "excelente",
  "observaciones": "Actualización de calidad"
}
```

**Ejemplo:**
```
PUT http://localhost:3000/api/harvests/10
```

---

### 11. ELIMINAR COSECHA (DELETE)
**Endpoint:** `DELETE /api/harvests/:id`

**Ejemplo:**
```
DELETE http://localhost:3000/api/harvests/10
```

---

## 💰 VENTAS (GET, POST)

### 12. OBTENER TODAS LAS VENTAS (GET)
**Endpoint:** `GET /api/sales`

**Query Parameters (opcionales):**
- `socio_id`: SOC001
- `start_date`: 2024-01-01
- `end_date`: 2024-12-31
- `cliente_id`: 1
- `page`: 1
- `limit`: 50

**URL completa:**
```
GET http://localhost:3000/api/sales?socio_id=SOC001&start_date=2024-01-01
```

---

### 13. CREAR VENTA (POST)
**Endpoint:** `POST /api/sales`

**Body (JSON):**
```json
{
  "cliente_id": 1,
  "socio_id": "SOC001",
  "tipo_cultivo_id": 1,
  "cantidad": 50.00,
  "precio_unitario": 5.50,
  "observaciones": "Venta al por mayor"
}
```

**Respuesta exitosa (201):**
```json
{
  "success": true,
  "message": "Venta registrada exitosamente",
  "data": {
    "id": 5,
    "cliente_id": 1,
    "socio_id": "SOC001",
    "total": 275.00,
    "comision_socio": 41.25
  }
}
```

---

## 📦 INVENTARIO (GET)

### 14. OBTENER INVENTARIO (GET)
**Endpoint:** `GET /api/inventory`

**Query Parameters (opcionales):**
- `categoria`: planta|fertilizante|pesticida|herramienta|otro
- `page`: 1
- `limit`: 50

**URL completa:**
```
GET http://localhost:3000/api/inventory?categoria=planta&page=1&limit=10
```

---

### 15. OBTENER MOVIMIENTOS DE INVENTARIO (GET)
**Endpoint:** `GET /api/inventory/movements`

**Query Parameters (opcionales):**
- `inventario_id`: 1
- `page`: 1
- `limit`: 50

**URL completa:**
```
GET http://localhost:3000/api/inventory/movements?inventario_id=1
```

---

## 📊 REPORTES (GET)

### 16. OBTENER ESTADÍSTICAS DEL DASHBOARD (GET)
**Endpoint:** `GET /api/reports/dashboard`

**Ejemplo:**
```
GET http://localhost:3000/api/reports/dashboard
```

**Respuesta exitosa (200):**
```json
{
  "success": true,
  "data": {
    "total_inventario": 4,
    "total_cosechas": 25,
    "total_ventas": 10,
    "socios_activos": 3,
    "ventas_mes": 1250.50
  }
}
```

---

### 17. OBTENER REPORTE DE VENTAS (GET)
**Endpoint:** `GET /api/reports/sales`

**Query Parameters (opcionales):**
- `start_date`: 2024-01-01
- `end_date`: 2024-12-31

**URL completa:**
```
GET http://localhost:3000/api/reports/sales?start_date=2024-01-01&end_date=2024-12-31
```

---

### 18. OBTENER REPORTE DE COSECHAS (GET)
**Endpoint:** `GET /api/reports/harvests`

**Query Parameters (opcionales):**
- `start_date`: 2024-01-01
- `end_date`: 2024-12-31

**URL completa:**
```
GET http://localhost:3000/api/reports/harvests?start_date=2024-01-01
```

---

## 🔍 AUDITORÍAS (GET, POST)

### 19. OBTENER AUDITORÍAS (GET)
**Endpoint:** `GET /api/audits`

**Query Parameters (opcionales):**
- `tipo`: inventario|cosechas|ventas|general
- `estado`: pendiente|en_proceso|completada|rechazada
- `page`: 1
- `limit`: 50

**URL completa:**
```
GET http://localhost:3000/api/audits?tipo=inventario&estado=pendiente
```

---

### 20. CREAR AUDITORÍA (POST)
**Endpoint:** `POST /api/audits`

**Body (JSON):**
```json
{
  "tipo": "inventario",
  "descripcion": "Auditoría trimestral de inventario",
  "fecha_auditoria": "2024-03-20",
  "observaciones": "Revisar stock de fertilizantes"
}
```

---

## ⚙️ CONFIGURACIÓN (GET, PUT)

### 21. OBTENER CONFIGURACIÓN (GET)
**Endpoint:** `GET /api/config`

**Ejemplo:**
```
GET http://localhost:3000/api/config
```

---

### 22. ACTUALIZAR CONFIGURACIÓN (PUT)
**Endpoint:** `PUT /api/config/:clave`

**Body (JSON):**
```json
{
  "valor": "lunes,miercoles,viernes,sabado"
}
```

**Ejemplo:**
```
PUT http://localhost:3000/api/config/dias_cosecha
```

---

## 🏥 HEALTH CHECK

### 23. VERIFICAR SALUD DEL SERVIDOR (GET)
**Endpoint:** `GET /api/health`

**Ejemplo:**
```
GET http://localhost:3000/api/health
```

**Respuesta exitosa (200):**
```json
{
  "status": "OK",
  "message": "FLORICOOP API funcionando correctamente",
  "timestamp": "2024-03-15T10:30:00.000Z",
  "version": "1.0.0"
}
```

---

## 📝 EJEMPLOS DE ERRORES

### Error 400 (Datos inválidos)
```json
{
  "error": "Datos inválidos",
  "details": [
    {
      "msg": "Invalid value",
      "param": "email",
      "location": "body"
    }
  ]
}
```

### Error 401 (No autenticado)
```json
{
  "error": "Credenciales inválidas",
  "message": "Email o contraseña incorrectos"
}
```

### Error 403 (Acceso denegado)
```json
{
  "error": "Acceso denegado",
  "message": "Solo los administradores pueden registrar usuarios"
}
```

### Error 404 (No encontrado)
```json
{
  "error": "Cosecha no encontrada",
  "message": "La cosecha especificada no existe"
}
```

### Error 500 (Error interno)
```json
{
  "error": "Error interno del servidor",
  "message": "Error al obtener cosechas"
}
```

---

## 🧪 CHECKLIST PARA POSTMAN/APIDOG

Para cumplir con el requisito de **"al menos 2 endpoints por cada verbo HTTP"**, usa estos ejemplos:

### ✅ GET (Consultas)
1. ✅ `GET /api/auth/profile` - Obtener perfil del usuario
2. ✅ `GET /api/users` - Listar usuarios
3. ✅ `GET /api/harvests` - Listar cosechas
4. ✅ `GET /api/sales` - Listar ventas
5. ✅ `GET /api/inventory` - Listar inventario
6. ✅ `GET /api/reports/dashboard` - Dashboard estadísticas

### ✅ POST (Crear)
1. ✅ `POST /api/auth/login` - Login
2. ✅ `POST /api/users` - Crear usuario
3. ✅ `POST /api/harvests` - Crear cosecha
4. ✅ `POST /api/sales` - Crear venta

### ✅ PUT (Actualizar)
1. ✅ `PUT /api/users/:id` - Actualizar usuario
2. ✅ `PUT /api/harvests/:id` - Actualizar cosecha
3. ✅ `PUT /api/config/:clave` - Actualizar configuración

### ✅ DELETE (Eliminar)
1. ✅ `DELETE /api/users/:id` - Eliminar usuario
2. ✅ `DELETE /api/harvests/:id` - Eliminar cosecha

### ✅ PATCH (Parche - si aplica)
- Tu API no usa PATCH, pero tienes suficientes endpoints para GET, POST, PUT, DELETE

---

## 🚀 PASOS PARA PROBAR EN POSTMAN

1. **Inicia el servidor:**
   ```bash
   cd backend
   npm start
   ```

2. **Crea una nueva colección en Postman** llamada "FLORICOOP API"

3. **Importa estas variables de entorno:**
   - `base_url`: `http://localhost:3000/api`
   - `token`: (déjalo vacío por ahora)

4. **Prueba el Login primero:**
   - Método: POST
   - URL: `{{base_url}}/auth/login`
   - Body: JSON con email y password
   - Copia el `token` de la respuesta

5. **Configura el token en los headers:**
   - Ve a la colección → Variables
   - Pega el token en la variable `token`
   - Crea un header pre-request: `Authorization: Bearer {{token}}`

6. **Prueba los demás endpoints** siguiendo los ejemplos de arriba

---

## 📸 CAPTURAS NECESARIAS PARA EL ENTREGABLE

Para cada endpoint que pruebes, toma capturas de:
1. ✅ **Request** (método, URL, headers, body)
2. ✅ **Response exitosa** (200, 201) con el JSON completo
3. ✅ **Response de error** (400, 401, 404, 500) para demostrar validación

**Mínimo requerido:** 2 endpoints exitosos y validados por cada verbo HTTP (GET, POST, PUT, DELETE)

---

¡Listo! Con esta guía puedes probar todos los endpoints de tu API. 🎉

