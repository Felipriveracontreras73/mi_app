const express = require('express');
const { body, validationResult } = require('express-validator');
const { query } = require('../config/database');
const { authenticateToken, authorize } = require('../middleware/auth');

const router = express.Router();

// Obtener auditorías
router.get('/', authenticateToken, authorize('administrador', 'presidente'), async (req, res) => {
  try {
    const { tipo, estado, page = 1, limit = 50 } = req.query;
    
    let sql = `
      SELECT a.*, u.nombre as auditor_nombre
      FROM auditorias a
      JOIN usuarios u ON a.usuario_auditor_id = u.id
      WHERE 1=1
    `;
    
    const params = [];
    
    if (tipo) {
      sql += ' AND a.tipo = ?';
      params.push(tipo);
    }
    
    if (estado) {
      sql += ' AND a.estado = ?';
      params.push(estado);
    }
    
    sql += ' ORDER BY a.fecha_creacion DESC';
    
    // Paginación
    const offset = (page - 1) * limit;
    sql += ' LIMIT ? OFFSET ?';
    params.push(parseInt(limit), offset);
    
    const auditorias = await query(sql, params);
    
    res.json({
      success: true,
      data: auditorias,
      pagination: {
        page: parseInt(page),
        limit: parseInt(limit),
        total: auditorias.length
      }
    });
    
  } catch (error) {
    console.error('Error al obtener auditorías:', error);
    res.status(500).json({
      error: 'Error interno del servidor',
      message: 'Error al obtener auditorías'
    });
  }
});

// Crear auditoría
router.post('/', [
  body('tipo').isIn(['inventario', 'cosechas', 'ventas', 'general']),
  body('descripcion').isString().notEmpty(),
  body('fecha_auditoria').isISO8601()
], authenticateToken, authorize('administrador', 'presidente'), async (req, res) => {
  try {
    const errors = validationResult(req);
    if (!errors.isEmpty()) {
      return res.status(400).json({
        error: 'Datos inválidos',
        details: errors.array()
      });
    }

    const { tipo, descripcion, fecha_auditoria, observaciones } = req.body;

    const result = await query(
      `INSERT INTO auditorias (tipo, descripcion, fecha_auditoria, usuario_auditor_id, observaciones, estado) 
       VALUES (?, ?, ?, ?, ?, 'pendiente')`,
      [tipo, descripcion, fecha_auditoria, req.user.id, observaciones]
    );

    res.status(201).json({
      success: true,
      message: 'Auditoría creada exitosamente',
      data: {
        id: result.insertId,
        tipo,
        descripcion,
        fecha_auditoria
      }
    });

  } catch (error) {
    console.error('Error al crear auditoría:', error);
    res.status(500).json({
      error: 'Error interno del servidor',
      message: 'Error al crear auditoría'
    });
  }
});

module.exports = router;
