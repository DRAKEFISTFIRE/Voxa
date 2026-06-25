require('dotenv').config();
const express = require('express');
const cors = require('cors');
const helmet = require('helmet');
const morgan = require('morgan');
const rateLimit = require('express-rate-limit');
const connectDB = require('./config/database');

const app = express();

// ─── Conectar base de datos ───────────────────────────────────────────────────
connectDB();

// ─── Middleware global ────────────────────────────────────────────────────────
app.use(helmet());                          // Headers de seguridad
app.use(cors());                            // Permitir peticiones de Flutter
app.use(express.json());                    // Parsear JSON del body
app.use(morgan('dev'));                      // Log de peticiones en consola

// Rate limiting: máximo 100 peticiones por 15 minutos por IP
const limiter = rateLimit({
  windowMs: 15 * 60 * 1000,
  max: 100,
  message: { success: false, message: 'Demasiadas peticiones, espera un momento.' },
});
app.use('/api', limiter);

// ─── Rutas ────────────────────────────────────────────────────────────────────
app.use('/api/auth',    require('./routes/auth'));
app.use('/api/levels',  require('./routes/levels'));
app.use('/api/lessons', require('./routes/lessons'));
app.use('/api/game',    require('./routes/game'));

// Health check
app.get('/api/health', (req, res) => {
  res.json({ success: true, message: 'LinguaDark API funcionando ✅', env: process.env.NODE_ENV });
});

// 404 handler
app.use((req, res) => {
  res.status(404).json({ success: false, message: `Ruta ${req.originalUrl} no encontrada` });
});

// Error handler global
app.use((err, req, res, next) => {
  console.error(err.stack);
  res.status(500).json({ success: false, message: 'Error interno del servidor' });
});

// ─── Arrancar servidor ────────────────────────────────────────────────────────
const PORT = process.env.PORT || 3000;
app.listen(PORT, () => {
  console.log(`\n🚀 LinguaDark API corriendo en http://localhost:${PORT}`);
  console.log(`   Entorno: ${process.env.NODE_ENV}`);
  console.log(`   Health:  http://localhost:${PORT}/api/health\n`);
});