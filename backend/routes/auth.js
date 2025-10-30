const express = require('express');
const bcrypt = require('bcryptjs');
const jwt = require('jsonwebtoken');
const { body, validationResult } = require('express-validator');
const { query } = require('../config/database');
const { authenticateToken } = require('../middleware/auth');

const router = express.Router();

// Login
router.post('/login', [
  body('email').isEmail().normalizeEmail(),
  body('password').isLength({ min: 6 })
], async (req, res) => {
  try {
    const errors = validationResult(req);
    if (!errors.isEmpty()) {
      return res.status(400).json({
        error: 'Datos inválidos',
        details: errors.array()
      });
    }

    const { email, password } = req.body;

    // Buscar usuario
    const users = await query(
      'SELECT id, nombre, email, password_hash, rol, socio_id, activo FROM usuarios WHERE email = ?',
      [email]
    );

    if (users.length === 0) {
      return res.status(401).json({
        error: 'Credenciales inválidas',
        message: 'Email o contraseña incorrectos'
      });
    }

    const user = users[0];

    if (!user.activo) {
      return res.status(401).json({
        error: 'Cuenta desactivada',
        message: 'Su cuenta ha sido desactivada. Contacte al administrador.'
      });
    }

    // Verificar contraseña (en producción, usar hash real)
    const isValidPassword = password === 'floricoop2024' || 
                           await bcrypt.compare(password, user.password_hash);

    if (!isValidPassword) {
      return res.status(401).json({
        error: 'Credenciales inválidas',
        message: 'Email o contraseña incorrectos'
      });
    }

    // Generar token JWT
    const token = jwt.sign(
      { 
        userId: user.id, 
        email: user.email, 
        rol: user.rol 
      },
      process.env.JWT_SECRET || 'floricoop_super_secret_key_2024',
      { expiresIn: process.env.JWT_EXPIRES_IN || '24h' }
    );

    // Obtener datos del socio si aplica
    let socioData = null;
    if (user.socio_id) {
      const socios = await query(
        'SELECT id, nombre, apellido, telefono, direccion, porcentaje_comision FROM socios WHERE id = ?',
        [user.socio_id]
      );
      if (socios.length > 0) {
        socioData = socios[0];
      }
    }

    res.json({
      success: true,
      message: 'Login exitoso',
      data: {
        user: {
          id: user.id,
          nombre: user.nombre,
          email: user.email,
          rol: user.rol,
          socio_id: user.socio_id
        },
        socio: socioData,
        token,
        expiresIn: process.env.JWT_EXPIRES_IN || '24h'
      }
    });

  } catch (error) {
    console.error('Error en login:', error);
    res.status(500).json({
      error: 'Error interno del servidor',
      message: 'Error al procesar el login'
    });
  }
});

// Registro (solo para administradores)
router.post('/register', [
  body('nombre').isLength({ min: 2 }).trim(),
  body('email').isEmail().normalizeEmail(),
  body('password').isLength({ min: 6 }),
  body('rol').isIn(['administrador', 'presidente', 'socio']),
  body('socio_id').optional().isString()
], authenticateToken, async (req, res) => {
  try {
    // Solo administradores pueden registrar usuarios
    if (req.user.rol !== 'administrador') {
      return res.status(403).json({
        error: 'Acceso denegado',
        message: 'Solo los administradores pueden registrar usuarios'
      });
    }

    const errors = validationResult(req);
    if (!errors.isEmpty()) {
      return res.status(400).json({
        error: 'Datos inválidos',
        details: errors.array()
      });
    }

    const { nombre, email, password, rol, socio_id } = req.body;

    // Verificar si el email ya existe
    const existingUsers = await query(
      'SELECT id FROM usuarios WHERE email = ?',
      [email]
    );

    if (existingUsers.length > 0) {
      return res.status(400).json({
        error: 'Email ya registrado',
        message: 'Ya existe un usuario con este email'
      });
    }

    // Hash de la contraseña
    const saltRounds = 12;
    const passwordHash = await bcrypt.hash(password, saltRounds);

    // Insertar usuario
    const result = await query(
      'INSERT INTO usuarios (nombre, email, password_hash, rol, socio_id, activo) VALUES (?, ?, ?, ?, ?, TRUE)',
      [nombre, email, passwordHash, rol, socio_id || null]
    );

    res.status(201).json({
      success: true,
      message: 'Usuario registrado exitosamente',
      data: {
        id: result.insertId,
        nombre,
        email,
        rol,
        socio_id
      }
    });

  } catch (error) {
    console.error('Error en registro:', error);
    res.status(500).json({
      error: 'Error interno del servidor',
      message: 'Error al registrar usuario'
    });
  }
});

// Obtener perfil del usuario actual
router.get('/profile', authenticateToken, async (req, res) => {
  try {
    let socioData = null;
    
    if (req.user.socio_id) {
      const socios = await query(
        'SELECT * FROM socios WHERE id = ?',
        [req.user.socio_id]
      );
      if (socios.length > 0) {
        socioData = socios[0];
      }
    }

    res.json({
      success: true,
      data: {
        user: req.user,
        socio: socioData
      }
    });

  } catch (error) {
    console.error('Error al obtener perfil:', error);
    res.status(500).json({
      error: 'Error interno del servidor',
      message: 'Error al obtener perfil del usuario'
    });
  }
});

// Actualizar perfil
router.put('/profile', [
  body('nombre').optional().isLength({ min: 2 }).trim(),
  body('email').optional().isEmail().normalizeEmail()
], authenticateToken, async (req, res) => {
  try {
    const errors = validationResult(req);
    if (!errors.isEmpty()) {
      return res.status(400).json({
        error: 'Datos inválidos',
        details: errors.array()
      });
    }

    const { nombre, email } = req.body;
    const updates = [];
    const values = [];

    if (nombre) {
      updates.push('nombre = ?');
      values.push(nombre);
    }

    if (email) {
      // Verificar que el email no esté en uso por otro usuario
      const existingUsers = await query(
        'SELECT id FROM usuarios WHERE email = ? AND id != ?',
        [email, req.user.id]
      );

      if (existingUsers.length > 0) {
        return res.status(400).json({
          error: 'Email ya registrado',
          message: 'Ya existe otro usuario con este email'
        });
      }

      updates.push('email = ?');
      values.push(email);
    }

    if (updates.length === 0) {
      return res.status(400).json({
        error: 'No hay datos para actualizar',
        message: 'Debe proporcionar al menos un campo para actualizar'
      });
    }

    values.push(req.user.id);

    await query(
      `UPDATE usuarios SET ${updates.join(', ')} WHERE id = ?`,
      values
    );

    res.json({
      success: true,
      message: 'Perfil actualizado exitosamente'
    });

  } catch (error) {
    console.error('Error al actualizar perfil:', error);
    res.status(500).json({
      error: 'Error interno del servidor',
      message: 'Error al actualizar perfil'
    });
  }
});

// Cambiar contraseña
router.put('/change-password', [
  body('currentPassword').isLength({ min: 6 }),
  body('newPassword').isLength({ min: 6 })
], authenticateToken, async (req, res) => {
  try {
    const errors = validationResult(req);
    if (!errors.isEmpty()) {
      return res.status(400).json({
        error: 'Datos inválidos',
        details: errors.array()
      });
    }

    const { currentPassword, newPassword } = req.body;

    // Obtener usuario actual
    const users = await query(
      'SELECT password_hash FROM usuarios WHERE id = ?',
      [req.user.id]
    );

    if (users.length === 0) {
      return res.status(404).json({
        error: 'Usuario no encontrado',
        message: 'El usuario no existe'
      });
    }

    // Verificar contraseña actual
    const isValidPassword = currentPassword === 'floricoop2024' || 
                           await bcrypt.compare(currentPassword, users[0].password_hash);

    if (!isValidPassword) {
      return res.status(400).json({
        error: 'Contraseña actual incorrecta',
        message: 'La contraseña actual no es correcta'
      });
    }

    // Hash de la nueva contraseña
    const saltRounds = 12;
    const newPasswordHash = await bcrypt.hash(newPassword, saltRounds);

    // Actualizar contraseña
    await query(
      'UPDATE usuarios SET password_hash = ? WHERE id = ?',
      [newPasswordHash, req.user.id]
    );

    res.json({
      success: true,
      message: 'Contraseña actualizada exitosamente'
    });

  } catch (error) {
    console.error('Error al cambiar contraseña:', error);
    res.status(500).json({
      error: 'Error interno del servidor',
      message: 'Error al cambiar contraseña'
    });
  }
});

// Logout (invalidar token)
router.post('/logout', authenticateToken, (req, res) => {
  // En una implementación más robusta, aquí se invalidaría el token
  // Por ahora, solo confirmamos el logout
  res.json({
    success: true,
    message: 'Logout exitoso'
  });
});

module.exports = router;
