const mongoose = require('mongoose');

// ─── Sub-schemas de ejercicios ────────────────────────────────────────────────

// Ejercicio de traducción: "¿Cómo se dice 'Hola'?"
const translationExerciseSchema = new mongoose.Schema({
  type:           { type: String, default: 'translation' },
  question:       { type: String, required: true },   // "¿Cómo se dice 'Buenos días'?"
  correctAnswer:  { type: String, required: true },   // "Guten Morgen"
  wrongAnswers:   [{ type: String }],                 // ["Guten Tag", "Auf Wiedersehen", "Danke"]
  hint:           { type: String, default: null },
  audioUrl:       { type: String, default: null },    // Pronunciación de la respuesta
}, { _id: false });

// Ejercicio de completar el hueco: "Ich ___ Student"
const fillBlankExerciseSchema = new mongoose.Schema({
  type:          { type: String, default: 'fill_blank' },
  sentence:      { type: String, required: true },   // "Ich ___ ein Student."
  correctAnswer: { type: String, required: true },   // "bin"
  wrongAnswers:  [{ type: String }],                 // ["bist", "ist", "sind"]
  translation:   { type: String, required: true },   // "Yo soy un estudiante."
}, { _id: false });

// Ejercicio de emparejar palabras
const matchPairsExerciseSchema = new mongoose.Schema({
  type:  { type: String, default: 'match_pairs' },
  pairs: [{
    german:  { type: String, required: true },  // "Hund"
    spanish: { type: String, required: true },  // "Perro"
    emoji:   { type: String, default: null },   // "🐕"
  }],
}, { _id: false });

// Ejercicio de escuchar y escribir (dictado)
const listenWriteExerciseSchema = new mongoose.Schema({
  type:          { type: String, default: 'listen_write' },
  audioUrl:      { type: String, required: true },
  correctAnswer: { type: String, required: true },
  hint:          { type: String, default: null },
}, { _id: false });

// ─── Main schema ──────────────────────────────────────────────────────────────

const lessonSchema = new mongoose.Schema({
  // Referencia al nivel
  level: {
    type: mongoose.Schema.Types.ObjectId,
    ref: 'Level',
    required: true,
  },

  // Identificador del nivel (redundante pero útil para queries sin populate)
  levelCode: {
    type: String,
    enum: ['A1', 'A2', 'B1', 'B2', 'C1', 'C2'],
    required: true,
  },

  // Info básica
  title:       { type: String, required: true },   // "Saludos básicos"
  subtitle:    { type: String, required: true },   // "Lektion 1"
  description: { type: String, default: '' },
  emoji:       { type: String, default: '📖' },

  // Orden dentro del nivel
  order: { type: Number, required: true },

  // XP que da al completarla
  xpReward:   { type: Number, default: 10 },
  gemsReward: { type: Number, default: 0 },

  // Tiempo estimado en minutos
  estimatedMinutes: { type: Number, default: 5 },

  // Vocabulario de la lección (palabras nuevas que aprende el usuario)
  vocabulary: [{
    german:      { type: String, required: true },   // "Hallo"
    spanish:     { type: String, required: true },   // "Hola"
    example:     { type: String, default: null },    // "Hallo! Wie geht es dir?"
    audioUrl:    { type: String, default: null },
    emoji:       { type: String, default: null },
  }],

  // Ejercicios — usamos un array genérico con type discriminator
  // En producción usarías mongoose discriminators, aquí simplificamos
  // con un Mixed que la app interpreta según el campo "type"
  exercises: [{
    type:          { type: String, enum: ['translation', 'fill_blank', 'match_pairs', 'listen_write'], required: true },
    question:      { type: String },
    sentence:      { type: String },
    correctAnswer: { type: String },
    wrongAnswers:  [String],
    translation:   { type: String },
    hint:          { type: String },
    audioUrl:      { type: String },
    pairs:         [{ german: String, spanish: String, emoji: String }],
  }],

  // Requisito: lección anterior que debe completarse antes
  prerequisite: {
    type: mongoose.Schema.Types.ObjectId,
    ref: 'Lesson',
    default: null,
  },

  isActive: { type: Boolean, default: true },

}, { timestamps: true });

// Index compuesto: buscar lecciones de un nivel ordenadas
lessonSchema.index({ level: 1, order: 1 });
lessonSchema.index({ levelCode: 1, order: 1 });

module.exports = mongoose.model('Lesson', lessonSchema);