const express = require('express');
const { body, validationResult } = require('express-validator');
const { query } = require('../config/database');
const { authenticateToken, authorizeSocioOrAdmin } = require('../middleware/auth');

const router = express.Router();

// Obtener inventario
router.get('/', authenticateToken, authorizeSocioOrAdmin, async (req, res) => {
  try {
    const { categoria, page = 1, limit = 50 } = req.query;
    
    let sql = 'SELECT * FROM vista_inventario_alertas WHERE 1=1';
    const params = [];
    
    if (categoria) {
      sql += ' AND categoria = ?';
      params.push(categoria);
    }
    
    sql += ' ORDER BY nombre';
    
    // Paginación
    const offset = (page - 1) * limit;
    sql += ' LIMIT ? OFFSET ?';
    params.push(parseInt(limit), offset);
    
    const inventario = await query(sql, params);
    
    res.json({
      success: true,
      data: inventario,
      pagination: {
        page: parseInt(page),
        limit: parseInt(limit),
        total: inventario.length
      }
    });
    
  } catch (error) {
    console.error('Error al obtener inventario:', error);
    res.status(500).json({
      error: 'Error interno del servidor',
      message: 'Error al obtener inventario'
    });
  }
});

// Obtener movimientos de inventario
router.get('/movements', authenticateToken, authorizeSocioOrAdmin, async (req, res) => {
  try {
    const { inventario_id, page = 1, limit = 50 } = req.query;
    
    let sql = `
      SELECT m.*, i.nombre as inventario_nombre, u.nombre as usuario_nombre
      FROM movimientos_inventario m
      JOIN inventario i ON m.inventario_id = i.id
      JOIN usuarios u ON m.usuario_id = u.id
      WHERE 1=1
    `;
    
    const params = [];
    
    if (inventario_id) {
      sql += ' AND m.inventario_id = ?';
      params.push(inventario_id);
    }
    
    sql += ' ORDER BY m.fecha_movimiento DESC';
    
    // Paginación
    const offset = (page - 1) * limit;
    sql += ' LIMIT ? OFFSET ?';
    params.push(parseInt(limit), offset);
    
    const movimientos = await query(sql, params);
    
    res.json({
      success: true,
      data: movimientos,
      pagination: {
        page: parseInt(page),
        limit: parseInt(limit),
        total: movimientos.length
      }
    });
    
  } catch (error) {
    console.error('Error al obtener movimientos:', error);
    res.status(500).json({
      error: 'Error interno del servidor',
      message: 'Error al obtener movimientos de inventario'
    });
  }
});

module.exports = router;
