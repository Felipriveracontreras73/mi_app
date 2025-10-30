const swaggerUi = require('swagger-ui-express');
const swaggerJSDoc = require('swagger-jsdoc');

const options = {
  definition: {
    openapi: '3.0.0',
    info: {
      title: 'FLORICOOP API',
      version: '1.0.0',
      description: 'Documentación de la API REST para FLORICOOP',
    },
    servers: [{ url: 'http://localhost:3000/api' }],
    components: {
      securitySchemes: {
        bearerAuth: {
          type: 'http',
          scheme: 'bearer',
          bearerFormat: 'JWT',
        },
      },
    },
    security: [{ bearerAuth: [] }],
    paths: {
      '/auth/login': {
        post: {
          summary: 'Login de usuario',
          requestBody: {
            required: true,
            content: {
              'application/json': {
                schema: {
                  type: 'object',
                  properties: { email: { type: 'string' }, password: { type: 'string' } },
                  required: ['email', 'password'],
                },
              },
            },
          },
          responses: { '200': { description: 'Login exitoso' } },
        },
      },
      '/harvests': {
        get: { summary: 'Listar cosechas', responses: { '200': { description: 'OK' } } },
        post: {
          summary: 'Crear cosecha',
          requestBody: {
            required: true,
            content: { 'application/json': { schema: { $ref: '#/components/schemas/CrearCosecha' } } },
          },
          responses: { '201': { description: 'Creada' } },
        },
      },
      '/sales': {
        get: { summary: 'Listar ventas', responses: { '200': { description: 'OK' } } },
        post: {
          summary: 'Crear venta',
          requestBody: {
            required: true,
            content: { 'application/json': { schema: { $ref: '#/components/schemas/CrearVenta' } } },
          },
          responses: { '201': { description: 'Creada' } },
        },
      },
      '/inventory': { get: { summary: 'Inventario', responses: { '200': { description: 'OK' } } } },
      '/reports/dashboard': { get: { summary: 'Dashboard', responses: { '200': { description: 'OK' } } } },
    },
    components: {
      securitySchemes: {
        bearerAuth: { type: 'http', scheme: 'bearer', bearerFormat: 'JWT' },
      },
      schemas: {
        CrearCosecha: {
          type: 'object',
          properties: {
            socio_id: { type: 'string' },
            tipo_cultivo_id: { type: 'integer' },
            categoria_id: { type: 'integer' },
            cantidad: { type: 'number' },
            unidad: { type: 'string' },
            fecha_cosecha: { type: 'string', format: 'date' },
            dia_semana: { type: 'string' },
            calidad: { type: 'string' },
            observaciones: { type: 'string' },
          },
          required: ['socio_id', 'tipo_cultivo_id', 'categoria_id', 'cantidad', 'unidad', 'fecha_cosecha', 'dia_semana', 'calidad'],
        },
        CrearVenta: {
          type: 'object',
          properties: {
            cliente_id: { type: 'integer' },
            socio_id: { type: 'string' },
            tipo_cultivo_id: { type: 'integer' },
            cantidad: { type: 'number' },
            precio_unitario: { type: 'number' },
            total: { type: 'number' },
            comision_socio: { type: 'number' },
            observaciones: { type: 'string' },
          },
          required: ['cliente_id', 'socio_id', 'tipo_cultivo_id', 'cantidad', 'precio_unitario', 'total'],
        },
      },
    },
  },
  apis: [],
};

const swaggerSpec = swaggerJSDoc(options);

module.exports = { swaggerUi, swaggerSpec };


