const Lesson = require('../models/Lesson');
const Level = require('../models/Level');
const User = require('../models/User');
const Achievement = require('../models/Achievement');

// ─── GET /api/lessons ─────────────────────────────────────────────────────────
// Todas las lecciones del nivel del usuario, con estado (completada, bloqueada, activa)
exports.getLessons = async (req, res) => {
  try {
    const { levelCode } = req.query;
    const filter = { isActive: true };
    if (levelCode) filter.levelCode = levelCode;

    const lessons = await Lesson.find(filter)
      .sort({ levelCode: 1, order: 1 })
      .select('-exercises'); // No enviamos los ejercicios en el listado

    // Enriquecer con el progreso del usuario
    const completedIds = req.user.completedLessons.map((p) =>
      p.lesson.toString()
    );

    const enriched = lessons.map((lesson, index) => {
      const isCompleted = completedIds.includes(lesson._id.toString());
      const prevLesson = index > 0 ? lessons[index - 1] : null;
      const isLocked = prevLesson
        ? !completedIds.includes(prevLesson._id.toString())
        : false;

      const progress = req.user.completedLessons.find(
        (p) => p.lesson.toString() === lesson._id.toString()
      );

      return {
        ...lesson.toJSON(),
        isCompleted,
        isLocked,
        isActive: !isCompleted && !isLocked,
        score: progress?.score ?? null,
        xpEarned: progress?.xpEarned ?? null,
      };
    });

    res.json({ success: true, lessons: enriched });
  } catch (error) {
    res.status(500).json({ success: false, message: error.message });
  }
};

// ─── GET /api/lessons/:id ─────────────────────────────────────────────────────
// Lección completa con ejercicios (cuando el usuario la va a hacer)
exports.getLessonById = async (req, res) => {
  try {
    const lesson = await Lesson.findById(req.params.id).populate('level', 'code title color');
    if (!lesson) {
      return res.status(404).json({ success: false, message: 'Lección no encontrada' });
    }
    res.json({ success: true, lesson });
  } catch (error) {
    res.status(500).json({ success: false, message: error.message });
  }
};

// ─── POST /api/lessons/:id/complete ──────────────────────────────────────────
// El usuario completa una lección y envía su puntuación
exports.completeLesson = async (req, res) => {
  try {
    const { score, timeSpentSeconds } = req.body;
    const lesson = await Lesson.findById(req.params.id);

    if (!lesson) {
      return res.status(404).json({ success: false, message: 'Lección no encontrada' });
    }

    const user = await User.findById(req.user.id);
    const alreadyCompleted = user.hasCompletedLesson(lesson._id);

    // Calcular XP según puntuación
    // 100% → xpReward completo, 50% → mitad, etc.
    const xpMultiplier = score / 100;
    const xpEarned = Math.round(lesson.xpReward * xpMultiplier);
    const gemsEarned = score === 100 ? lesson.gemsReward : 0; // Gemas solo con perfecto

    if (!alreadyCompleted) {
      // Primera vez — guardar progreso
      user.completedLessons.push({
        lesson: lesson._id,
        score,
        xpEarned,
      });
      user.stats.totalLessons += 1;
      user.stats.totalWords += lesson.vocabulary.length;
    }

    // Siempre actualizar XP y racha (incluso en reintentos)
    user.addXp(xpEarned);
    user.gems += gemsEarned;
    user.updateStreak();

    // Actualizar tiempo de estudio
    if (timeSpentSeconds) {
      user.stats.totalMinutes += Math.round(timeSpentSeconds / 60);
    }

    // ── Comprobar logros ──────────────────────────────────────────────────────
    const newAchievements = await checkAchievements(user);

    await user.save();

    res.json({
      success: true,
      result: {
        xpEarned,
        gemsEarned,
        score,
        streak: user.streak.current,
        totalXp: user.xp,
        newAchievements,
        levelUp: false, // TODO: detectar subida de nivel de app
      },
    });
  } catch (error) {
    res.status(500).json({ success: false, message: error.message });
  }
};

// ─── Lógica de logros ─────────────────────────────────────────────────────────
async function checkAchievements(user) {
  const allAchievements = await Achievement.find({ isActive: true });
  const unlockedKeys = user.achievements.map((a) =>
    a.achievement?.key || a.achievement?.toString()
  );
  const newlyUnlocked = [];

  for (const ach of allAchievements) {
    if (unlockedKeys.includes(ach.key)) continue; // Ya lo tiene

    let unlocked = false;
    const { type, value } = ach.condition || {};

    switch (type) {
      case 'streak':
        unlocked = user.streak.current >= value;
        break;
      case 'lessons_completed':
        unlocked = user.stats.totalLessons >= value;
        break;
      case 'total_xp':
        unlocked = user.xp >= value;
        break;
      case 'total_words':
        unlocked = user.stats.totalWords >= value;
        break;
    }

    if (unlocked) {
      user.achievements.push({ achievement: ach._id });
      user.xp += ach.xpReward;
      user.gems += ach.gemsReward;
      newlyUnlocked.push(ach);
    }
  }

  return newlyUnlocked;
}