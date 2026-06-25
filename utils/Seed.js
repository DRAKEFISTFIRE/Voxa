require('dotenv').config();
const mongoose = require('mongoose');
const Level = require('../models/Level');
const Lesson = require('../models/Lesson');
const Achievement = require('../models/Achievement');

const connectDB = require('../config/database');

// ─── Datos de niveles ─────────────────────────────────────────────────────────
const levels = [
  { code: 'A1', title: 'Anfänger',        subtitle: 'Principiante absoluto',     description: 'Aprende a saludar, presentarte y sobrevivir en alemán.', emoji: '🌱', color: '#4CAF50', order: 1, xpRequired: 0 },
  { code: 'A2', title: 'Grundkenntnisse', subtitle: 'Conocimientos básicos',      description: 'Conversaciones simples del día a día.', emoji: '📖', color: '#2196F3', order: 2, xpRequired: 200 },
  { code: 'B1', title: 'Mittelstufe',     subtitle: 'Nivel intermedio',           description: 'Puedes desenvolverte en la mayoría de situaciones.', emoji: '💬', color: '#9C27B0', order: 3, xpRequired: 600 },
  { code: 'B2', title: 'Oberstufe',       subtitle: 'Intermedio alto',            description: 'Fluidez en temas complejos y abstractos.', emoji: '🎯', color: '#FF5722', order: 4, xpRequired: 1400 },
  { code: 'C1', title: 'Fortgeschritten', subtitle: 'Nivel avanzado',             description: 'Dominas el alemán con precisión y espontaneidad.', emoji: '🔥', color: '#E91E63', order: 5, xpRequired: 2800 },
  { code: 'C2', title: 'Meisterschaft',   subtitle: 'Dominio nativo',             description: 'Nivel de hablante nativo o bilingüe.', emoji: '👑', color: '#E8A020', order: 6, xpRequired: 5000 },
];

// ─── Datos de lecciones A1 ────────────────────────────────────────────────────
const a1Lessons = [
  {
    levelCode: 'A1',
    title: 'Saludos básicos',
    subtitle: 'Lektion 1',
    description: 'Aprende a saludar y despedirte en alemán.',
    emoji: '🗣',
    order: 1,
    xpReward: 10,
    gemsReward: 2,
    estimatedMinutes: 5,
    vocabulary: [
      { german: 'Hallo',          spanish: 'Hola',              emoji: '👋' },
      { german: 'Guten Morgen',   spanish: 'Buenos días',       emoji: '🌅' },
      { german: 'Guten Tag',      spanish: 'Buenas tardes',     emoji: '☀️' },
      { german: 'Guten Abend',    spanish: 'Buenas noches',     emoji: '🌙' },
      { german: 'Auf Wiedersehen',spanish: 'Hasta luego',       emoji: '👋' },
      { german: 'Tschüss',        spanish: 'Chao',              emoji: '✌️' },
    ],
    exercises: [
      { type: 'translation', question: '¿Cómo se dice "Hola" en alemán?', correctAnswer: 'Hallo', wrongAnswers: ['Tschüss', 'Danke', 'Bitte'] },
      { type: 'translation', question: '¿Cómo se dice "Buenos días"?', correctAnswer: 'Guten Morgen', wrongAnswers: ['Guten Tag', 'Guten Abend', 'Hallo'] },
      { type: 'fill_blank', sentence: '___ Morgen!', correctAnswer: 'Guten', wrongAnswers: ['Hallo', 'Tschüss', 'Danke'], translation: '¡Buenos días!' },
      { type: 'match_pairs', pairs: [
        { german: 'Hallo',        spanish: 'Hola',          emoji: '👋' },
        { german: 'Tschüss',      spanish: 'Chao',          emoji: '✌️' },
        { german: 'Guten Morgen', spanish: 'Buenos días',   emoji: '🌅' },
      ]},
      { type: 'translation', question: '¿Cómo te despides formalmente?', correctAnswer: 'Auf Wiedersehen', wrongAnswers: ['Hallo', 'Tschüss', 'Guten Tag'] },
    ],
  },
  {
    levelCode: 'A1',
    title: 'Presentaciones',
    subtitle: 'Lektion 2',
    description: 'Aprende a presentarte y preguntar el nombre.',
    emoji: '🙋',
    order: 2,
    xpReward: 10,
    gemsReward: 2,
    estimatedMinutes: 5,
    vocabulary: [
      { german: 'Ich heiße',      spanish: 'Me llamo',          emoji: '📛' },
      { german: 'Wie heißt du?',  spanish: '¿Cómo te llamas?',  emoji: '❓' },
      { german: 'Ich bin',        spanish: 'Yo soy',            emoji: '👤' },
      { german: 'Woher kommst du?', spanish: '¿De dónde eres?', emoji: '🌍' },
      { german: 'Ich komme aus',  spanish: 'Yo vengo de',       emoji: '🏠' },
      { german: 'Freut mich',     spanish: 'Mucho gusto',       emoji: '🤝' },
    ],
    exercises: [
      { type: 'translation', question: '¿Cómo dices "Me llamo Max"?', correctAnswer: 'Ich heiße Max', wrongAnswers: ['Ich bin Max', 'Ich komme Max', 'Ich heißt Max'] },
      { type: 'fill_blank', sentence: 'Ich ___ Student.', correctAnswer: 'bin', wrongAnswers: ['bist', 'ist', 'sind'], translation: 'Yo soy un estudiante.' },
      { type: 'translation', question: '¿Cómo preguntas de dónde es alguien?', correctAnswer: 'Woher kommst du?', wrongAnswers: ['Wie heißt du?', 'Wie alt bist du?', 'Was machst du?'] },
    ],
  },
  {
    levelCode: 'A1',
    title: 'Números 1-20',
    subtitle: 'Lektion 3',
    description: 'Aprende a contar del 1 al 20.',
    emoji: '🔢',
    order: 3,
    xpReward: 15,
    gemsReward: 3,
    estimatedMinutes: 8,
    vocabulary: [
      { german: 'eins',  spanish: 'uno',   emoji: '1️⃣' },
      { german: 'zwei',  spanish: 'dos',   emoji: '2️⃣' },
      { german: 'drei',  spanish: 'tres',  emoji: '3️⃣' },
      { german: 'vier',  spanish: 'cuatro',emoji: '4️⃣' },
      { german: 'fünf',  spanish: 'cinco', emoji: '5️⃣' },
      { german: 'zehn',  spanish: 'diez',  emoji: '🔟' },
      { german: 'zwanzig', spanish: 'veinte', emoji: '2️⃣0️⃣' },
    ],
    exercises: [
      { type: 'translation', question: '¿Cómo se dice "cinco"?', correctAnswer: 'fünf', wrongAnswers: ['vier', 'sechs', 'drei'] },
      { type: 'match_pairs', pairs: [
        { german: 'eins',  spanish: 'uno',   emoji: '1️⃣' },
        { german: 'zwei',  spanish: 'dos',   emoji: '2️⃣' },
        { german: 'drei',  spanish: 'tres',  emoji: '3️⃣' },
        { german: 'vier',  spanish: 'cuatro',emoji: '4️⃣' },
      ]},
    ],
  },
  {
    levelCode: 'A1',
    title: 'Colores',
    subtitle: 'Lektion 4',
    description: 'Los colores en alemán.',
    emoji: '🎨',
    order: 4,
    xpReward: 10,
    gemsReward: 2,
    estimatedMinutes: 5,
    vocabulary: [
      { german: 'rot',    spanish: 'rojo',    emoji: '🔴' },
      { german: 'blau',   spanish: 'azul',    emoji: '🔵' },
      { german: 'grün',   spanish: 'verde',   emoji: '🟢' },
      { german: 'gelb',   spanish: 'amarillo',emoji: '🟡' },
      { german: 'schwarz',spanish: 'negro',   emoji: '⚫' },
      { german: 'weiß',   spanish: 'blanco',  emoji: '⚪' },
    ],
    exercises: [
      { type: 'translation', question: '¿Cómo se dice "azul"?', correctAnswer: 'blau', wrongAnswers: ['rot', 'grün', 'gelb'] },
      { type: 'translation', question: '¿Cómo se dice "rojo"?', correctAnswer: 'rot', wrongAnswers: ['blau', 'schwarz', 'weiß'] },
    ],
  },
  {
    levelCode: 'A1',
    title: 'La familia',
    subtitle: 'Lektion 5',
    description: 'Habla sobre tu familia en alemán.',
    emoji: '👨‍👩‍👧',
    order: 5,
    xpReward: 15,
    gemsReward: 3,
    estimatedMinutes: 7,
    vocabulary: [
      { german: 'die Mutter',  spanish: 'la madre',   emoji: '👩' },
      { german: 'der Vater',   spanish: 'el padre',   emoji: '👨' },
      { german: 'der Bruder',  spanish: 'el hermano', emoji: '👦' },
      { german: 'die Schwester', spanish: 'la hermana', emoji: '👧' },
      { german: 'die Familie', spanish: 'la familia', emoji: '👨‍👩‍👧' },
    ],
    exercises: [
      { type: 'translation', question: '¿Cómo se dice "la madre"?', correctAnswer: 'die Mutter', wrongAnswers: ['der Vater', 'die Schwester', 'der Bruder'] },
      { type: 'match_pairs', pairs: [
        { german: 'die Mutter',  spanish: 'la madre',   emoji: '👩' },
        { german: 'der Vater',   spanish: 'el padre',   emoji: '👨' },
        { german: 'der Bruder',  spanish: 'el hermano', emoji: '👦' },
      ]},
    ],
  },
];

// ─── Logros ───────────────────────────────────────────────────────────────────
const achievements = [
  { key: 'welcome',       title: '¡Willkommen!',     description: 'Te has registrado en LinguaDark',       emoji: '🎉', category: 'special',  rarity: 'common',    xpReward: 10,  gemsReward: 5,  order: 1, condition: { type: 'special', value: 1 } },
  { key: 'first_lesson',  title: 'Primera lección',  description: 'Completa tu primera lección',           emoji: '🎯', category: 'lessons',  rarity: 'common',    xpReward: 20,  gemsReward: 5,  order: 2, condition: { type: 'lessons_completed', value: 1 } },
  { key: 'streak_3',      title: 'En racha',          description: '3 días consecutivos estudiando',        emoji: '🔥', category: 'streak',   rarity: 'common',    xpReward: 30,  gemsReward: 10, order: 3, condition: { type: 'streak', value: 3 } },
  { key: 'streak_7',      title: 'Una semana',        description: '7 días consecutivos estudiando',        emoji: '⚡', category: 'streak',   rarity: 'rare',      xpReward: 70,  gemsReward: 20, order: 4, condition: { type: 'streak', value: 7 } },
  { key: 'streak_30',     title: 'Imparable',         description: '30 días consecutivos estudiando',       emoji: '💎', category: 'streak',   rarity: 'epic',      xpReward: 300, gemsReward: 50, order: 5, condition: { type: 'streak', value: 30 } },
  { key: 'lessons_5',     title: 'Estudiante',        description: 'Completa 5 lecciones',                  emoji: '📚', category: 'lessons',  rarity: 'common',    xpReward: 50,  gemsReward: 10, order: 6, condition: { type: 'lessons_completed', value: 5 } },
  { key: 'lessons_20',    title: 'Dedicado',          description: 'Completa 20 lecciones',                 emoji: '🏆', category: 'lessons',  rarity: 'rare',      xpReward: 150, gemsReward: 30, order: 7, condition: { type: 'lessons_completed', value: 20 } },
  { key: 'xp_100',        title: 'Primer centenar',   description: 'Consigue 100 XP',                       emoji: '⭐', category: 'xp',       rarity: 'common',    xpReward: 20,  gemsReward: 5,  order: 8, condition: { type: 'total_xp', value: 100 } },
  { key: 'xp_1000',       title: 'Mil puntos',        description: 'Consigue 1000 XP',                      emoji: '🌟', category: 'xp',       rarity: 'rare',      xpReward: 100, gemsReward: 25, order: 9, condition: { type: 'total_xp', value: 1000 } },
  { key: 'words_50',      title: 'Vocabulario base',  description: 'Aprende 50 palabras en alemán',         emoji: '📝', category: 'vocabulary', rarity: 'common',  xpReward: 50,  gemsReward: 10, order: 10, condition: { type: 'total_words', value: 50 } },
  { key: 'words_200',     title: 'Lexikón',           description: 'Aprende 200 palabras en alemán',        emoji: '🧠', category: 'vocabulary', rarity: 'epic',    xpReward: 200, gemsReward: 40, order: 11, condition: { type: 'total_words', value: 200 } },
  { key: 'legendary_1',   title: 'Leyenda',           description: 'Completa todas las lecciones de A1',   emoji: '👑', category: 'special',  rarity: 'legendary', xpReward: 500, gemsReward: 100, order: 12, condition: { type: 'lessons_completed', value: 5 } },
];

// ─── Seed ─────────────────────────────────────────────────────────────────────
const seed = async () => {
  await connectDB();
  console.log('🌱 Seeding database...');

  // Limpiar
  await Level.deleteMany({});
  await Lesson.deleteMany({});
  await Achievement.deleteMany({});
  console.log('🗑  Colecciones limpiadas');

  // Insertar niveles
  const insertedLevels = await Level.insertMany(levels);
  console.log(`✅ ${insertedLevels.length} niveles insertados`);

  // Insertar logros
  const insertedAchievements = await Achievement.insertMany(achievements);
  console.log(`✅ ${insertedAchievements.length} logros insertados`);

  // Insertar lecciones A1 con referencia al nivel
  const a1Level = insertedLevels.find((l) => l.code === 'A1');
  const lessonsWithLevel = a1Lessons.map((l) => ({ ...l, level: a1Level._id }));
  const insertedLessons = await Lesson.insertMany(lessonsWithLevel);
  console.log(`✅ ${insertedLessons.length} lecciones A1 insertadas`);

  console.log('\n🎉 Seed completado!');
  console.log('   Puedes arrancar el servidor con: npm run dev');
  process.exit(0);
};

seed().catch((err) => {
  console.error('❌ Error en seed:', err);
  process.exit(1);
});