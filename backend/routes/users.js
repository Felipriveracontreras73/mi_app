const express = require('express');
const { body, validationResult } = require('express-validator');
const { query } = require('../config/database');
const { authenticateToken, authorize } = require('../middleware/auth');

const router = express.Router();

// Obtener todos los usuarios (solo administradores)
router.get('/', authenticateToken, authorize('administrador'), async (req, res) => {
  try {
    const { page = 1, limit = 50, rol, activo } = req.query;
    
    let sql = `
      SELECT u.id, u.nombre, u.email, u.rol, u.socio_id, u.activo, u.fecha_creacion,
             s.nombre as socio_nombre, s.apellido as socio_apellido
      FROM usuarios u
      LEFT JOIN socios s ON u.socio_id = s.id
      WHERE 1=1
    `;
    
    const params = [];
    
    if (rol) {
      sql += ' AND u.rol = ?';
      params.push(rol);
    }
    
    if (activo !== undefined) {
      sql += ' AND u.activo = ?';
      params.push(activo === 'true');
    }
    
    sql += ' ORDER BY u.nombre';
    
    // Paginación
    const offset = (page - 1) * limit;
    sql += ' LIMIT ? OFFSET ?';
    params.push(parseInt(limit), offset);
    
    const users = await query(sql, params);
    
    // Contar total
    let countSql = 'SELECT COUNT(*) as total FROM usuarios u WHERE 1=1';
    const countParams = [];
    
    if (rol) {
      countSql += ' AND u.rol = ?';
      countParams.push(rol);
    }
    
    if (activo !== undefined) {
      countSql += ' AND u.activo = ?';
      countParams.push(activo === 'true');
    }
    
    const countResult = await query(countSql, countParams);
    const total = countResult[0].total;
    
    res.json({
      success: true,
      data: users,
      pagination: {
        page: parseInt(page),
        limit: parseInt(limit),
        total,
        pages: Math.ceil(total / limit)
      }
    });
    
  } catch (error) {
    console.error('Error al obtener usuarios:', error);
    res.status(500).json({
      error: 'Error interno del servidor',
      message: 'Error al obtener usuarios'
    });
  }
});

// Obtener usuario por ID
router.get('/:id', authenticateToken, async (req, res) => {
  try {
    const { id } = req.params;
    
    // Solo administradores pueden ver cualquier usuario, otros solo su propio perfil
    if (req.user.rol !== 'administrador' && req.user.id !== parseInt(id)) {
      return res.status(403).json({
        error: 'Acceso denegado',
        message: 'Solo puede ver su propio perfil'
      });
    }
    
    const users = await query(`
      SELECT u.id, u.nombre, u.email, u.rol, u.socio_id, u.activo, u.fecha_creacion,
             s.nombre as socio_nombre, s.apellido as socio_apellido, s.telefono, s.direccion
      FROM usuarios u
      LEFT JOIN socios s ON u.socio_id = s.id
      WHERE u.id = ?
    `, [id]);
    
    if (users.length === 0) {
      return res.status(404).json({
        error: 'Usuario no encontrado',
        message: 'El usuario especificado no existe'
      });
    }
    
    res.json({
      success: true,
      data: users[0]
    });
    
  } catch (error) {
    console.error('Error al obtener usuario:', error);
    res.status(500).json({
      error: 'Error interno del servidor',
      message: 'Error al obtener usuario'
    });
  }
});

// Crear usuario (solo administradores)
router.post('/', [
  body('nombre').isLength({ min: 2 }).trim(),
  body('email').isEmail().normalizeEmail(),
  body('password').isLength({ min: 6 }),
  body('rol').isIn(['administrador', 'presidente', 'socio']),
  body('socio_id').optional().isString()
], authenticateToken, authorize('administrador'), async (req, res) => {
  try {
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

    // Verificar que el socio existe si se proporciona
    if (socio_id) {
      const socios = await query(
        'SELECT id FROM socios WHERE id = ? AND activo = TRUE',
        [socio_id]
      );
      
      if (socios.length === 0) {
        return res.status(400).json({
          error: 'Socio no encontrado',
          message: 'El socio especificado no existe o está inactivo'
        });
      }
    }

    // Hash de la contraseña
    const bcrypt = require('bcryptjs');
    const saltRounds = 12;
    const passwordHash = await bcrypt.hash(password, saltRounds);

    // Insertar usuario
    const result = await query(
      'INSERT INTO usuarios (nombre, email, password_hash, rol, socio_id, activo) VALUES (?, ?, ?, ?, ?, TRUE)',
      [nombre, email, passwordHash, rol, socio_id || null]
    );

    res.status(201).json({
      success: true,
      message: 'Usuario creado exitosamente',
      data: {
        id: result.insertId,
        nombre,
        email,
        rol,
        socio_id
      }
    });

  } catch (error) {
    console.error('Error al crear usuario:', error);
    res.status(500).json({
      error: 'Error interno del servidor',
      message: 'Error al crear usuario'
    });
  }
});

// Actualizar usuario
router.put('/:id', [
  body('nombre').optional().isLength({ min: 2 }).trim(),
  body('email').optional().isEmail().normalizeEmail(),
  body('rol').optional().isIn(['administrador', 'presidente', 'socio']),
  body('socio_id').optional().isString(),
  body('activo').optional().isBoolean()
], authenticateToken, async (req, res) => {
  try {
    const errors = validationResult(req);
    if (!errors.isEmpty()) {
      return res.status(400).json({
        error: 'Datos inválidos',
        details: errors.array()
      });
    }

    const { id } = req.params;
    const updates = req.body;

    // Solo administradores pueden actualizar cualquier usuario, otros solo su propio perfil
    if (req.user.rol !== 'administrador' && req.user.id !== parseInt(id)) {
      return res.status(403).json({
        error: 'Acceso denegado',
        message: 'Solo puede actualizar su propio perfil'
      });
    }

    // Los socios no pueden cambiar su rol o estado
    if (req.user.rol === 'socio' && (updates.rol || updates.activo !== undefined)) {
      return res.status(403).json({
        error: 'Acceso denegado',
        message: 'No puede cambiar su rol o estado'
      });
    }

    // Verificar que el usuario existe
    const users = await query('SELECT id FROM usuarios WHERE id = ?', [id]);
    if (users.length === 0) {
      return res.status(404).json({
        error: 'Usuario no encontrado',
        message: 'El usuario especificado no existe'
      });
    }

    // Verificar email único si se está actualizando
    if (updates.email) {
      const existingUsers = await query(
        'SELECT id FROM usuarios WHERE email = ? AND id != ?',
        [updates.email, id]
      );
      
      if (existingUsers.length > 0) {
        return res.status(400).json({
          error: 'Email ya registrado',
          message: 'Ya existe otro usuario con este email'
        });
      }
    }

    // Verificar socio si se está actualizando
    if (updates.socio_id) {
      const socios = await query(
        'SELECT id FROM socios WHERE id = ? AND activo = TRUE',
        [updates.socio_id]
      );
      
      if (socios.length === 0) {
        return res.status(400).json({
          error: 'Socio no encontrado',
          message: 'El socio especificado no existe o está inactivo'
        });
      }
    }

    // Construir query de actualización
    const updateFields = [];
    const updateValues = [];

    Object.keys(updates).forEach(key => {
      if (updates[key] !== undefined) {
        updateFields.push(`${key} = ?`);
        updateValues.push(updates[key]);
      }
    });

    if (updateFields.length === 0) {
      return res.status(400).json({
        error: 'No hay datos para actualizar',
        message: 'Debe proporcionar al menos un campo para actualizar'
      });
    }

    updateValues.push(id);

    await query(
      `UPDATE usuarios SET ${updateFields.join(', ')} WHERE id = ?`,
      updateValues
    );

    res.json({
      success: true,
      message: 'Usuario actualizado exitosamente'
    });

  } catch (error) {
    console.error('Error al actualizar usuario:', error);
    res.status(500).json({
      error: 'Error interno del servidor',
      message: 'Error al actualizar usuario'
    });
  }
});

// Eliminar usuario (solo administradores)
router.delete('/:id', authenticateToken, authorize('administrador'), async (req, res) => {
  try {
    const { id } = req.params;

    // No permitir eliminar el propio usuario
    if (req.user.id === parseInt(id)) {
      return res.status(400).json({
        error: 'Operación no permitida',
        message: 'No puede eliminar su propio usuario'
      });
    }

    // Verificar que el usuario existe
    const users = await query('SELECT id FROM usuarios WHERE id = ?', [id]);
    if (users.length === 0) {
      return res.status(404).json({
        error: 'Usuario no encontrado',
        message: 'El usuario especificado no existe'
      });
    }

    // En lugar de eliminar, desactivar
    await query('UPDATE usuarios SET activo = FALSE WHERE id = ?', [id]);

    res.json({
      success: true,
      message: 'Usuario desactivado exitosamente'
    });

  } catch (error) {
    console.error('Error al eliminar usuario:', error);
    res.status(500).json({
      error: 'Error interno del servidor',
      message: 'Error al eliminar usuario'
    });
  }
});

// Activar/Desactivar usuario (solo administradores)
router.patch('/:id/toggle-status', authenticateToken, authorize('administrador'), async (req, res) => {
  try {
    const { id } = req.params;

    // No permitir cambiar el estado del propio usuario
    if (req.user.id === parseInt(id)) {
      return res.status(400).json({
        error: 'Operación no permitida',
        message: 'No puede cambiar el estado de su propio usuario'
      });
    }

    // Obtener estado actual
    const users = await query('SELECT activo FROM usuarios WHERE id = ?', [id]);
    if (users.length === 0) {
      return res.status(404).json({
        error: 'Usuario no encontrado',
        message: 'El usuario especificado no existe'
      });
    }

    const newStatus = !users[0].activo;
    await query('UPDATE usuarios SET activo = ? WHERE id = ?', [newStatus, id]);

    res.json({
      success: true,
      message: `Usuario ${newStatus ? 'activado' : 'desactivado'} exitosamente`,
      data: {
        activo: newStatus
      }
    });

  } catch (error) {
    console.error('Error al cambiar estado del usuario:', error);
    res.status(500).json({
      error: 'Error interno del servidor',
      message: 'Error al cambiar estado del usuario'
    });
  }
});

module.exports = router;
