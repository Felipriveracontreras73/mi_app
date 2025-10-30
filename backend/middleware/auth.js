const jwt = require('jsonwebtoken');
const { query } = require('../config/database');

// Middleware de autenticación (DESACTIVADO: API sin autenticación)
const authenticateToken = async (req, res, next) => {
  // Se fuerza un usuario dummy administrador para mantener compatibilidad
  // con rutas que esperan req.user (por ejemplo, para auditoría o usuario_id).
  req.user = { id: 0, nombre: 'demo', email: 'demo@local', rol: 'administrador', socio_id: null };
  return next();
};

// Middleware de autorización por roles
const authorize = (...roles) => {
  return (req, res, next) => next();
};

// Middleware para verificar que es el propio usuario o admin
const authorizeUserOrAdmin = (req, res, next) => next();

// Middleware para verificar que es socio o admin
const authorizeSocioOrAdmin = (req, res, next) => next();

// Middleware para verificar que es admin o presidente
const authorizeAdminOrPresident = (req, res, next) => next();

module.exports = {
  authenticateToken,
  authorize,
  authorizeUserOrAdmin,
  authorizeSocioOrAdmin,
  authorizeAdminOrPresident
};
