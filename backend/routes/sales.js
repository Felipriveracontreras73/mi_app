const express = require('express');
const { body, validationResult } = require('express-validator');
const { query, transaction } = require('../config/database');
const { authenticateToken, authorizeSocioOrAdmin } = require('../middleware/auth');

const router = express.Router();

// Obtener todas las ventas
router.get('/', authenticateToken, authorizeSocioOrAdmin, async (req, res) => {
  try {
    const { socio_id, start_date, end_date, cliente_id, page = 1, limit = 50 } = req.query;
    
    let sql = `
      SELECT v.*, c.nombre as cliente_nombre, s.nombre as socio_nombre, 
             s.apellido as socio_apellido, tc.nombre as tipo_cultivo_nombre
      FROM ventas v
      JOIN clientes c ON v.cliente_id = c.id
      JOIN socios s ON v.socio_id = s.id
      JOIN tipos_cultivo tc ON v.tipo_cultivo_id = tc.id
      WHERE 1=1
    `;
    
    const params = [];
    
    if (socio_id) {
      sql += ' AND v.socio_id = ?';
      params.push(socio_id);
    }
    
    if (start_date) {
      sql += ' AND DATE(v.fecha_venta) >= ?';
      params.push(start_date);
    }
    
    if (end_date) {
      sql += ' AND DATE(v.fecha_venta) <= ?';
      params.push(end_date);
    }
    
    if (cliente_id) {
      sql += ' AND v.cliente_id = ?';
      params.push(cliente_id);
    }
    
    // Solo socios pueden ver sus propias ventas
    if (req.user.rol === 'socio' && req.user.socio_id) {
      sql += ' AND v.socio_id = ?';
      params.push(req.user.socio_id);
    }
    
    sql += ' ORDER BY v.fecha_venta DESC';
    
    // Paginación
    const offset = (page - 1) * limit;
    sql += ' LIMIT ? OFFSET ?';
    params.push(parseInt(limit), offset);
    
    const ventas = await query(sql, params);
    
    res.json({
      success: true,
      data: ventas,
      pagination: {
        page: parseInt(page),
        limit: parseInt(limit),
        total: ventas.length
      }
    });
    
  } catch (error) {
    console.error('Error al obtener ventas:', error);
    res.status(500).json({
      error: 'Error interno del servidor',
      message: 'Error al obtener ventas'
    });
  }
});

// Crear nueva venta
router.post('/', [
  body('cliente_id').isInt({ min: 1 }),
  body('socio_id').isString().notEmpty(),
  body('tipo_cultivo_id').isInt({ min: 1 }),
  body('cantidad').isFloat({ min: 0.01 }),
  body('precio_unitario').isFloat({ min: 0.01 }),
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

    const { cliente_id, socio_id, tipo_cultivo_id, cantidad, precio_unitario, observaciones } = req.body;

    // Calcular total y comisión
    const total = cantidad * precio_unitario;
    const comision_socio = total * 0.15; // 15% comisión por defecto

    // Crear venta en transacción
    const result = await transaction(async (conn) => {
      // Insertar venta
      const [ventaResult] = await conn.execute(
        `INSERT INTO ventas (cliente_id, socio_id, tipo_cultivo_id, cantidad, 
         precio_unitario, total, comision_socio, observaciones, usuario_id) 
         VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)`,
        [cliente_id, socio_id, tipo_cultivo_id, cantidad, precio_unitario, total, comision_socio, observaciones, req.user.id]
      );

      // Actualizar inventario
      await conn.execute(
        'CALL ActualizarInventarioVenta(?, ?, ?)',
        [tipo_cultivo_id, cantidad, req.user.id]
      );

      return ventaResult;
    });

    res.status(201).json({
      success: true,
      message: 'Venta registrada exitosamente',
      data: {
        id: result.insertId,
        cliente_id,
        socio_id,
        tipo_cultivo_id,
        cantidad,
        precio_unitario,
        total,
        comision_socio
      }
    });

  } catch (error) {
    console.error('Error al crear venta:', error);
    res.status(500).json({
      error: 'Error interno del servidor',
      message: 'Error al registrar venta'
    });
  }
});

module.exports = router;
