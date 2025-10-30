const express = require('express');
const { body, validationResult, query: queryValidator } = require('express-validator');
const { query, transaction } = require('../config/database');
const { authenticateToken, authorizeSocioOrAdmin } = require('../middleware/auth');

const router = express.Router();

// Obtener todas las cosechas
router.get('/', authenticateToken, authorizeSocioOrAdmin, async (req, res) => {
  try {
    const { socio_id, start_date, end_date, categoria, tipo_cultivo, page = 1, limit = 50 } = req.query;
    
    let sql = `
      SELECT c.*, s.nombre as socio_nombre, s.apellido as socio_apellido,
             tc.nombre as tipo_cultivo_nombre, cat.nombre as categoria_nombre
      FROM cosechas c
      JOIN socios s ON c.socio_id = s.id
      JOIN tipos_cultivo tc ON c.tipo_cultivo_id = tc.id
      JOIN categorias_cosecha cat ON c.categoria_id = cat.id
      WHERE 1=1
    `;
    
    const params = [];
    
    // Filtros
    if (socio_id) {
      sql += ' AND c.socio_id = ?';
      params.push(socio_id);
    }
    
    if (start_date) {
      sql += ' AND c.fecha_cosecha >= ?';
      params.push(start_date);
    }
    
    if (end_date) {
      sql += ' AND c.fecha_cosecha <= ?';
      params.push(end_date);
    }
    
    if (categoria) {
      sql += ' AND c.categoria_id = ?';
      params.push(categoria);
    }
    
    if (tipo_cultivo) {
      sql += ' AND c.tipo_cultivo_id = ?';
      params.push(tipo_cultivo);
    }
    
    // Solo socios pueden ver sus propias cosechas
    if (req.user.rol === 'socio' && req.user.socio_id) {
      sql += ' AND c.socio_id = ?';
      params.push(req.user.socio_id);
    }
    
    sql += ' ORDER BY c.fecha_cosecha DESC';
    
    // Paginación
    const offset = (page - 1) * limit;
    sql += ' LIMIT ? OFFSET ?';
    params.push(parseInt(limit), offset);
    
    const cosechas = await query(sql, params);
    
    // Contar total para paginación
    let countSql = `
      SELECT COUNT(*) as total
      FROM cosechas c
      JOIN socios s ON c.socio_id = s.id
      WHERE 1=1
    `;
    
    const countParams = [];
    
    if (socio_id) {
      countSql += ' AND c.socio_id = ?';
      countParams.push(socio_id);
    }
    
    if (start_date) {
      countSql += ' AND c.fecha_cosecha >= ?';
      countParams.push(start_date);
    }
    
    if (end_date) {
      countSql += ' AND c.fecha_cosecha <= ?';
      countParams.push(end_date);
    }
    
    if (categoria) {
      countSql += ' AND c.categoria_id = ?';
      countParams.push(categoria);
    }
    
    if (tipo_cultivo) {
      countSql += ' AND c.tipo_cultivo_id = ?';
      countParams.push(tipo_cultivo);
    }
    
    if (req.user.rol === 'socio' && req.user.socio_id) {
      countSql += ' AND c.socio_id = ?';
      countParams.push(req.user.socio_id);
    }
    
    const countResult = await query(countSql, countParams);
    const total = countResult[0].total;
    
    res.json({
      success: true,
      data: cosechas,
      pagination: {
        page: parseInt(page),
        limit: parseInt(limit),
        total,
        pages: Math.ceil(total / limit)
      }
    });
    
  } catch (error) {
    console.error('Error al obtener cosechas:', error);
    res.status(500).json({
      error: 'Error interno del servidor',
      message: 'Error al obtener cosechas'
    });
  }
});

// Obtener cosecha por ID
router.get('/:id', authenticateToken, authorizeSocioOrAdmin, async (req, res) => {
  try {
    const { id } = req.params;
    
    let sql = `
      SELECT c.*, s.nombre as socio_nombre, s.apellido as socio_apellido,
             tc.nombre as tipo_cultivo_nombre, cat.nombre as categoria_nombre
      FROM cosechas c
      JOIN socios s ON c.socio_id = s.id
      JOIN tipos_cultivo tc ON c.tipo_cultivo_id = tc.id
      JOIN categorias_cosecha cat ON c.categoria_id = cat.id
      WHERE c.id = ?
    `;
    
    const params = [id];
    
    // Solo socios pueden ver sus propias cosechas
    if (req.user.rol === 'socio' && req.user.socio_id) {
      sql += ' AND c.socio_id = ?';
      params.push(req.user.socio_id);
    }
    
    const cosechas = await query(sql, params);
    
    if (cosechas.length === 0) {
      return res.status(404).json({
        error: 'Cosecha no encontrada',
        message: 'La cosecha especificada no existe'
      });
    }
    
    res.json({
      success: true,
      data: cosechas[0]
    });
    
  } catch (error) {
    console.error('Error al obtener cosecha:', error);
    res.status(500).json({
      error: 'Error interno del servidor',
      message: 'Error al obtener cosecha'
    });
  }
});

// Crear nueva cosecha
router.post('/', [
  body('socio_id').isString().notEmpty(),
  body('tipo_cultivo_id').isInt({ min: 1 }),
  body('categoria_id').isInt({ min: 1 }),
  body('cantidad').isFloat({ min: 0.01 }),
  body('unidad').optional().isString(),
  body('fecha_cosecha').isISO8601(),
  body('dia_semana').isIn(['lunes', 'martes', 'miercoles', 'jueves', 'viernes', 'sabado', 'domingo']),
  body('calidad').optional().isIn(['excelente', 'buena', 'regular', 'mala']),
  body('observaciones').optional().isString()
], authenticateToken, authorizeSocioOrAdmin, async (req, res) => {
  try {
    const errors = validationResult(req);
    if (!errors.isEmpty()) {
      return res.status(400).json({
        error: 'Datos inválidos',
        details: errors.array()
      });
    }

    const {
      socio_id,
      tipo_cultivo_id,
      categoria_id,
      cantidad,
      unidad = 'kg',
      fecha_cosecha,
      dia_semana,
      calidad = 'buena',
      observaciones
    } = req.body;

    // Verificar que el socio existe
    const socios = await query('SELECT id FROM socios WHERE id = ? AND activo = TRUE', [socio_id]);
    if (socios.length === 0) {
      return res.status(400).json({
        error: 'Socio no encontrado',
        message: 'El socio especificado no existe o está inactivo'
      });
    }

    // Solo socios pueden crear cosechas para sí mismos
    if (req.user.rol === 'socio' && req.user.socio_id !== socio_id) {
      return res.status(403).json({
        error: 'Acceso denegado',
        message: 'Solo puede crear cosechas para su propio perfil'
      });
    }

    // Verificar que el tipo de cultivo existe
    const tiposCultivo = await query('SELECT id FROM tipos_cultivo WHERE id = ? AND activo = TRUE', [tipo_cultivo_id]);
    if (tiposCultivo.length === 0) {
      return res.status(400).json({
        error: 'Tipo de cultivo no encontrado',
        message: 'El tipo de cultivo especificado no existe'
      });
    }

    // Verificar que la categoría existe
    const categorias = await query('SELECT id FROM categorias_cosecha WHERE id = ? AND activa = TRUE', [categoria_id]);
    if (categorias.length === 0) {
      return res.status(400).json({
        error: 'Categoría no encontrada',
        message: 'La categoría especificada no existe'
      });
    }

    // Crear cosecha en transacción
    const result = await transaction(async (conn) => {
      // Insertar cosecha
      const [cosechaResult] = await conn.execute(
        `INSERT INTO cosechas (socio_id, tipo_cultivo_id, categoria_id, cantidad, unidad, 
         fecha_cosecha, dia_semana, calidad, observaciones) 
         VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)`,
        [socio_id, tipo_cultivo_id, categoria_id, cantidad, unidad, fecha_cosecha, dia_semana, calidad, observaciones]
      );

      // Actualizar inventario usando el procedimiento almacenado
      await conn.execute(
        'CALL ActualizarInventarioCosecha(?, ?, ?)',
        [tipo_cultivo_id, cantidad, req.user.id]
      );

      return cosechaResult;
    });

    res.status(201).json({
      success: true,
      message: 'Cosecha registrada exitosamente',
      data: {
        id: result.insertId,
        socio_id,
        tipo_cultivo_id,
        categoria_id,
        cantidad,
        unidad,
        fecha_cosecha,
        dia_semana,
        calidad,
        observaciones
      }
    });

  } catch (error) {
    console.error('Error al crear cosecha:', error);
    res.status(500).json({
      error: 'Error interno del servidor',
      message: 'Error al registrar cosecha'
    });
  }
});

// Actualizar cosecha
router.put('/:id', [
  body('cantidad').optional().isFloat({ min: 0.01 }),
  body('unidad').optional().isString(),
  body('fecha_cosecha').optional().isISO8601(),
  body('dia_semana').optional().isIn(['lunes', 'martes', 'miercoles', 'jueves', 'viernes', 'sabado', 'domingo']),
  body('calidad').optional().isIn(['excelente', 'buena', 'regular', 'mala']),
  body('observaciones').optional().isString()
], authenticateToken, authorizeSocioOrAdmin, async (req, res) => {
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

    // Verificar que la cosecha existe y el usuario tiene acceso
    let sql = 'SELECT * FROM cosechas WHERE id = ?';
    const params = [id];

    if (req.user.rol === 'socio' && req.user.socio_id) {
      sql += ' AND socio_id = ?';
      params.push(req.user.socio_id);
    }

    const cosechas = await query(sql, params);

    if (cosechas.length === 0) {
      return res.status(404).json({
        error: 'Cosecha no encontrada',
        message: 'La cosecha especificada no existe o no tiene acceso a ella'
      });
    }

    const cosecha = cosechas[0];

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
      `UPDATE cosechas SET ${updateFields.join(', ')} WHERE id = ?`,
      updateValues
    );

    res.json({
      success: true,
      message: 'Cosecha actualizada exitosamente'
    });

  } catch (error) {
    console.error('Error al actualizar cosecha:', error);
    res.status(500).json({
      error: 'Error interno del servidor',
      message: 'Error al actualizar cosecha'
    });
  }
});

// Eliminar cosecha
router.delete('/:id', authenticateToken, authorizeSocioOrAdmin, async (req, res) => {
  try {
    const { id } = req.params;

    // Verificar que la cosecha existe y el usuario tiene acceso
    let sql = 'SELECT * FROM cosechas WHERE id = ?';
    const params = [id];

    if (req.user.rol === 'socio' && req.user.socio_id) {
      sql += ' AND socio_id = ?';
      params.push(req.user.socio_id);
    }

    const cosechas = await query(sql, params);

    if (cosechas.length === 0) {
      return res.status(404).json({
        error: 'Cosecha no encontrada',
        message: 'La cosecha especificada no existe o no tiene acceso a ella'
      });
    }

    await query('DELETE FROM cosechas WHERE id = ?', [id]);

    res.json({
      success: true,
      message: 'Cosecha eliminada exitosamente'
    });

  } catch (error) {
    console.error('Error al eliminar cosecha:', error);
    res.status(500).json({
      error: 'Error interno del servidor',
      message: 'Error al eliminar cosecha'
    });
  }
});

// Obtener estadísticas de cosechas
router.get('/stats/overview', authenticateToken, authorizeSocioOrAdmin, async (req, res) => {
  try {
    const { start_date, end_date, socio_id } = req.query;
    
    let sql = `
      SELECT 
        COUNT(*) as total_cosechas,
        SUM(cantidad) as cantidad_total,
        AVG(cantidad) as promedio_cantidad,
        COUNT(DISTINCT socio_id) as socios_activos,
        COUNT(DISTINCT tipo_cultivo_id) as tipos_cultivo
      FROM cosechas c
      WHERE 1=1
    `;
    
    const params = [];
    
    if (start_date) {
      sql += ' AND fecha_cosecha >= ?';
      params.push(start_date);
    }
    
    if (end_date) {
      sql += ' AND fecha_cosecha <= ?';
      params.push(end_date);
    }
    
    if (socio_id) {
      sql += ' AND socio_id = ?';
      params.push(socio_id);
    }
    
    if (req.user.rol === 'socio' && req.user.socio_id) {
      sql += ' AND socio_id = ?';
      params.push(req.user.socio_id);
    }
    
    const stats = await query(sql, params);
    
    res.json({
      success: true,
      data: stats[0]
    });
    
  } catch (error) {
    console.error('Error al obtener estadísticas:', error);
    res.status(500).json({
      error: 'Error interno del servidor',
      message: 'Error al obtener estadísticas de cosechas'
    });
  }
});

module.exports = router;
