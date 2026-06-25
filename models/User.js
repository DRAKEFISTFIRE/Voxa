const mongoose = require('mongoose');
const bcrypt = require('bcryptjs');

// ─── Sub-schemas ──────────────────────────────────────────────────────────────

// Registro de cada lección completada por el usuario
const lessonProgressSchema = new mongoose.Schema({
  lesson:      { type: mongoose.Schema.Types.ObjectId, ref: 'Lesson', required: true },
  completedAt: { type: Date, default: Date.now },
  score:       { type: Number, min: 0, max: 100, default: 0 },  // % aciertos
  xpEarned:   { type: Number, default: 0 },
  attempts:   { type: Number, default: 1 },
}, { _id: false });

// Logro desbloqueado
const achievementSchema = new mongoose.Schema({
  achievement: { type: mongoose.Schema.Types.ObjectId, ref: 'Achievement' },
  unlockedAt:  { type: Date, default: Date.now },
}, { _id: false });

// ─── Main schema ──────────────────────────────────────────────────────────────

const userSchema = new mongoose.Schema({
  // Datos básicos
  name:     { type: String, required: true, trim: true, minlength: 2 },
  email:    { type: String, required: true, unique: true, lowercase: true, trim: true },
  password: { type: String, required: true, minlength: 6, select: false },
  avatar:   { type: String, default: null }, // URL o null

  // Nivel de alemán seleccionado al registrarse
  germanLevel: {
    type: String,
    enum: ['A1', 'A2', 'B1', 'B2', 'C1', 'C2'],
    default: 'A1',
  },

  // ── Gamificación ──────────────────────────────────────────
  xp:    { type: Number, default: 0 },    // XP total acumulado
  gems:  { type: Number, default: 0 },    // Moneda premium (gemas)
  lives: { type: Number, default: 5, min: 0, max: 5 }, // Vidas (como Duolingo)
  livesRestoredAt: { type: Date, default: null }, // Para restaurar vidas con tiempo

  // Racha de días consecutivos
  streak: {
    current:  { type: Number, default: 0 },
    longest:  { type: Number, default: 0 },
    lastStudyDate: { type: Date, default: null },
  },

  // Liga actual (sube/baja según XP semanal)
  league: {
    type: String,
    enum: ['bronze', 'silver', 'gold', 'platinum', 'diamond'],
    default: 'bronze',
  },
  weeklyXp: { type: Number, default: 0 }, // XP de esta semana (para ligas)
  weeklyXpResetAt: { type: Date, default: null },

  // Progreso de lecciones
  completedLessons: [lessonProgressSchema],

  // Logros desbloqueados
  achievements: [achievementSchema],

  // Stats globales
  stats: {
    totalLessons:   { type: Number, default: 0 },
    totalWords:     { type: Number, default: 0 },    // Palabras aprendidas
    totalMinutes:   { type: Number, default: 0 },    // Tiempo de estudio
    correctAnswers: { type: Number, default: 0 },
    wrongAnswers:   { type: Number, default: 0 },
  },

  // Control de cuenta
  isActive:  { type: Boolean, default: true },
  lastLogin: { type: Date, default: null },

}, { timestamps: true }); // Añade createdAt y updatedAt automáticamente

// ─── Indexes ──────────────────────────────────────────────────────────────────
userSchema.index({ email: 1 });
userSchema.index({ xp: -1 }); // Para el leaderboard global
userSchema.index({ weeklyXp: -1 }); // Para el leaderboard semanal

// ─── Hooks (middleware de Mongoose) ───────────────────────────────────────────

// Pre-save: hashear la contraseña antes de guardar
// Solo se ejecuta si el campo password fue modificado
userSchema.pre('save', async function (next) {
  if (!this.isModified('password')) return next();
  this.password = await bcrypt.hash(this.password, 12);
  next();
});

// ─── Methods de instancia ─────────────────────────────────────────────────────

// Comparar contraseña en login
userSchema.methods.comparePassword = async function (candidatePassword) {
  return bcrypt.compare(candidatePassword, this.password);
};

// Comprobar si una lección ya fue completada
userSchema.methods.hasCompletedLesson = function (lessonId) {
  return this.completedLessons.some(
    (p) => p.lesson.toString() === lessonId.toString()
  );
};

// Actualizar la racha de días
userSchema.methods.updateStreak = function () {
  const today = new Date();
  today.setHours(0, 0, 0, 0);

  if (!this.streak.lastStudyDate) {
    // Primera vez que estudia
    this.streak.current = 1;
  } else {
    const last = new Date(this.streak.lastStudyDate);
    last.setHours(0, 0, 0, 0);
    const diffDays = Math.floor((today - last) / (1000 * 60 * 60 * 24));

    if (diffDays === 0) return; // Ya estudió hoy, no actualizar
    if (diffDays === 1) {
      this.streak.current += 1; // Día consecutivo
    } else {
      this.streak.current = 1; // Racha rota
    }
  }

  this.streak.lastStudyDate = today;
  if (this.streak.current > this.streak.longest) {
    this.streak.longest = this.streak.current;
  }
};

// Añadir XP con lógica de ligas
userSchema.methods.addXp = function (amount) {
  this.xp += amount;
  this.weeklyXp += amount;
  this._checkLeaguePromotion();
};

// Lógica interna de promoción de liga
userSchema.methods._checkLeaguePromotion = function () {
  const leagues = ['bronze', 'silver', 'gold', 'platinum', 'diamond'];
  const thresholds = [0, 500, 1500, 3500, 7000]; // XP total para cada liga
  for (let i = leagues.length - 1; i >= 0; i--) {
    if (this.xp >= thresholds[i]) {
      this.league = leagues[i];
      break;
    }
  }
};

// ─── Virtuals ─────────────────────────────────────────────────────────────────

// Level numérico basado en XP (no confundir con germanLevel)
userSchema.virtual('appLevel').get(function () {
  return Math.floor(this.xp / 100) + 1;
});

// XP necesario para el siguiente nivel de app
userSchema.virtual('xpToNextLevel').get(function () {
  const currentLevel = Math.floor(this.xp / 100) + 1;
  return currentLevel * 100 - this.xp;
});

// Precisión global
userSchema.virtual('accuracy').get(function () {
  const total = this.stats.correctAnswers + this.stats.wrongAnswers;
  if (total === 0) return 0;
  return Math.round((this.stats.correctAnswers / total) * 100);
});

// toJSON: incluir virtuals y excluir campos sensibles
userSchema.set('toJSON', {
  virtuals: true,
  transform: (doc, ret) => {
    delete ret.password;
    delete ret.__v;
    return ret;
  },
});

module.exports = mongoose.model('User', userSchema);