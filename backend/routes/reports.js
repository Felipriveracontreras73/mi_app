const express = require('express');
const { query } = require('../config/database');
const { authenticateToken } = require('../middleware/auth');

const router = express.Router();

// Dashboard de estadísticas
router.get('/dashboard', authenticateToken, async (req, res) => {
  try {
    const stats = await query(`
      SELECT 
        (SELECT COUNT(*) FROM inventario WHERE activo = TRUE) as total_inventario,
        (SELECT COUNT(*) FROM cosechas) as total_cosechas,
        (SELECT COUNT(*) FROM ventas WHERE estado = 'completada') as total_ventas,
        (SELECT COUNT(DISTINCT socio_id) FROM cosechas) as socios_activos,
        (SELECT COALESCE(SUM(total), 0) FROM ventas 
         WHERE estado = 'completada' AND MONTH(fecha_venta) = MONTH(CURDATE()) 
         AND YEAR(fecha_venta) = YEAR(CURDATE())) as ventas_mes
    `);
    
    res.json({
      success: true,
      data: stats[0]
    });
    
  } catch (error) {
    console.error('Error al obtener estadísticas:', error);
    res.status(500).json({
      error: 'Error interno del servidor',
      message: 'Error al obtener estadísticas del dashboard'
    });
  }
});

// Reporte de ventas
router.get('/sales', authenticateToken, async (req, res) => {
  try {
    const { start_date, end_date } = req.query;
    
    let sql = `
      SELECT 
        DATE(v.fecha_venta) as fecha,
        SUM(v.total) as total_dia,
        COUNT(v.id) as ventas_dia,
        AVG(v.total) as promedio_venta
      FROM ventas v
      WHERE v.estado = 'completada'
    `;
    
    const params = [];
    
    if (start_date) {
      sql += ' AND DATE(v.fecha_venta) >= ?';
      params.push(start_date);
    }
    
    if (end_date) {
      sql += ' AND DATE(v.fecha_venta) <= ?';
      params.push(end_date);
    }
    
    sql += ' GROUP BY DATE(v.fecha_venta) ORDER BY fecha DESC';
    
    const reporte = await query(sql, params);
    
    res.json({
      success: true,
      data: reporte
    });
    
  } catch (error) {
    console.error('Error al obtener reporte de ventas:', error);
    res.status(500).json({
      error: 'Error interno del servidor',
      message: 'Error al obtener reporte de ventas'
    });
  }
});

// Reporte de cosechas
router.get('/harvests', authenticateToken, async (req, res) => {
  try {
    const { start_date, end_date } = req.query;
    
    let sql = `
      SELECT 
        s.nombre as socio_nombre,
        s.apellido as socio_apellido,
        tc.nombre as tipo_cultivo,
        cat.nombre as categoria,
        SUM(c.cantidad) as cantidad_total,
        COUNT(c.id) as total_cosechas,
        AVG(c.cantidad) as promedio_cantidad
      FROM cosechas c
      JOIN socios s ON c.socio_id = s.id
      JOIN tipos_cultivo tc ON c.tipo_cultivo_id = tc.id
      JOIN categorias_cosecha cat ON c.categoria_id = cat.id
      WHERE 1=1
    `;
    
    const params = [];
    
    if (start_date) {
      sql += ' AND c.fecha_cosecha >= ?';
      params.push(start_date);
    }
    
    if (end_date) {
      sql += ' AND c.fecha_cosecha <= ?';
      params.push(end_date);
    }
    
    sql += ' GROUP BY s.id, tc.id, cat.id ORDER BY s.nombre, tc.nombre';
    
    const reporte = await query(sql, params);
    
    res.json({
      success: true,
      data: reporte
    });
    
  } catch (error) {
    console.error('Error al obtener reporte de cosechas:', error);
    res.status(500).json({
      error: 'Error interno del servidor',
      message: 'Error al obtener reporte de cosechas'
    });
  }
});

module.exports = router;
