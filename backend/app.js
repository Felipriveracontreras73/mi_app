const express = require('express');
const cors = require('cors');
const helmet = require('helmet');
const morgan = require('morgan');
const compression = require('compression');
const rateLimit = require('express-rate-limit');
require('dotenv').config();

const authRoutes = require('./routes/auth');
const userRoutes = require('./routes/users');
const harvestRoutes = require('./routes/harvests');
const salesRoutes = require('./routes/sales');
const inventoryRoutes = require('./routes/inventory');
const reportRoutes = require('./routes/reports');
const auditRoutes = require('./routes/audits');
const configRoutes = require('./routes/config');

const { swaggerUi, swaggerSpec } = require('./swagger');

const app = express();

// Seguridad y compresión
app.use(helmet());
app.use(compression());

// Rate limiting
const limiter = rateLimit({
  windowMs: 15 * 60 * 1000,
  max: 100,
  message: 'Demasiadas solicitudes desde esta IP, inténtalo de nuevo más tarde.'
});
app.use(limiter);

// CORS (permite origen del request en desarrollo y Postman)
app.use(cors({ origin: true, credentials: true }));

// Parsing
app.use(express.json({ limit: '10mb' }));
app.use(express.urlencoded({ extended: true }));

// Logging
app.use(morgan('combined'));

// Rutas API
app.use('/api/auth', authRoutes);
app.use('/api/users', userRoutes);
app.use('/api/harvests', harvestRoutes);
app.use('/api/sales', salesRoutes);
app.use('/api/inventory', inventoryRoutes);
app.use('/api/reports', reportRoutes);
app.use('/api/audits', auditRoutes);
app.use('/api/config', configRoutes);

// Salud
app.get('/api/health', (req, res) => {
  res.json({ status: 'OK', message: 'FLORICOOP API funcionando correctamente', timestamp: new Date().toISOString(), version: '1.0.0' });
});

// Swagger
app.use('/api/docs', swaggerUi.serve, swaggerUi.setup(swaggerSpec));

// Raíz
app.get('/', (req, res) => {
  res.json({ message: 'FLORICOOP Backend API', version: '1.0.0' });
});

// Errores
app.use((err, req, res, next) => {
  console.error(err.stack);
  res.status(500).json({ error: 'Error interno del servidor' });
});

// 404
app.use('*', (req, res) => {
  res.status(404).json({ error: 'Ruta no encontrada', message: `La ruta ${req.originalUrl} no existe` });
});

module.exports = app;


