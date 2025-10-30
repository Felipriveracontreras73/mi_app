const express = require('express');
const { body, validationResult } = require('express-validator');
const { query } = require('../config/database');
const { authenticateToken, authorize } = require('../middleware/auth');

const router = express.Router();

// Obtener configuración
router.get('/', authenticateToken, async (req, res) => {
  try {
    const config = await query('SELECT * FROM configuracion ORDER BY clave');
    
    const configObj = {};
    config.forEach(item => {
      configObj[item.clave] = {
        valor: item.valor,
        descripcion: item.descripcion,
        tipo: item.tipo
      };
    });
    
    res.json({
      success: true,
      data: configObj
    });
    
  } catch (error) {
    console.error('Error al obtener configuración:', error);
    res.status(500).json({
      error: 'Error interno del servidor',
      message: 'Error al obtener configuración'
    });
  }
});

// Actualizar configuración
router.put('/:clave', [
  body('valor').isString().notEmpty()
], authenticateToken, authorize('administrador'), async (req, res) => {
  try {
    const errors = validationResult(req);
    if (!errors.isEmpty()) {
      return res.status(400).json({
        error: 'Datos inválidos',
        details: errors.array()
      });
    }

    const { clave } = req.params;
    const { valor } = req.body;

    await query(
      'UPDATE configuracion SET valor = ?, fecha_actualizacion = NOW() WHERE clave = ?',
      [valor, clave]
    );

    res.json({
      success: true,
      message: 'Configuración actualizada exitosamente'
    });

  } catch (error) {
    console.error('Error al actualizar configuración:', error);
    res.status(500).json({
      error: 'Error interno del servidor',
      message: 'Error al actualizar configuración'
    });
  }
});

module.exports = router;
