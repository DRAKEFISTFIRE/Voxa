const mongoose = require('mongoose');

// Los logros se definen aquí y se referencian desde User.achievements
const achievementSchema = new mongoose.Schema({
  key:         { type: String, required: true, unique: true }, // 'first_lesson', 'streak_7'
  title:       { type: String, required: true },  // "Primera lección"
  description: { type: String, required: true },  // "Completa tu primera lección"
  emoji:       { type: String, required: true },  // "🎯"

  // Categoría visual
  category: {
    type: String,
    enum: ['streak', 'lessons', 'xp', 'accuracy', 'vocabulary', 'social', 'special'],
    required: true,
  },

  // Rareza (afecta el estilo visual en la app)
  rarity: {
    type: String,
    enum: ['common', 'rare', 'epic', 'legendary'],
    default: 'common',
  },

  // Recompensa al desbloquear
  xpReward:   { type: Number, default: 0 },
  gemsReward: { type: Number, default: 0 },

  // Condición para desbloquearse (la app lo evalúa)
  condition: {
    type:  { type: String }, // 'streak', 'lessons_completed', 'total_xp', 'accuracy'
    value: { type: Number }, // El valor a alcanzar
  },

  isActive: { type: Boolean, default: true },
  order:    { type: Number, default: 0 },

}, { timestamps: true });

module.exports = mongoose.model('Achievement', achievementSchema);