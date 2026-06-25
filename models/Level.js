const mongoose = require('mongoose');

// Un Level agrupa lecciones del mismo nivel de alemán (A1, A2, B1...)
const levelSchema = new mongoose.Schema({
  code: {
    type: String,
    required: true,
    unique: true,
    enum: ['A1', 'A2', 'B1', 'B2', 'C1', 'C2'],
  },

  // Info visual
  title:       { type: String, required: true },  // "Anfänger"
  subtitle:    { type: String, required: true },  // "Para principiantes absolutos"
  description: { type: String, required: true },
  emoji:       { type: String, default: '📚' },
  color:       { type: String, default: '#E8A020' }, // Color hex para la UI

  // Orden de desbloqueo (A1=1, A2=2...)
  order: { type: Number, required: true, unique: true },

  // XP mínimo para desbloquear este nivel
  xpRequired: { type: Number, default: 0 },

  // Estadísticas del nivel (calculadas, no se guardan en BD)
  // Las lecciones referencian al nivel, no al revés
  isActive: { type: Boolean, default: true },

}, { timestamps: true, toJSON: { virtuals: true } });

module.exports = mongoose.model('Level', levelSchema);