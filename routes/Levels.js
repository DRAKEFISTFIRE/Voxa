const express = require('express');
const router = express.Router();
const Level = require('../models/Level');
const { protect } = require('../middleware/auth');

// GET /api/levels — todos los niveles con conteo de lecciones y progreso
router.get('/', protect, async (req, res) => {
  try {
    const Lesson = require('../models/Lesson');
    const levels = await Level.find({ isActive: true }).sort({ order: 1 });

    const completedIds = req.user.completedLessons.map((p) =>
      p.lesson.toString()
    );

    const enriched = await Promise.all(
      levels.map(async (level) => {
        const totalLessons = await Lesson.countDocuments({
          levelCode: level.code,
          isActive: true,
        });

        const completedInLevel = await Lesson.countDocuments({
          levelCode: level.code,
          isActive: true,
          _id: { $in: completedIds },
        });

        const isUnlocked = req.user.xp >= level.xpRequired;

        return {
          ...level.toJSON(),
          totalLessons,
          completedLessons: completedInLevel,
          progress: totalLessons > 0
            ? Math.round((completedInLevel / totalLessons) * 100)
            : 0,
          isUnlocked,
          isCurrent: req.user.germanLevel === level.code,
        };
      })
    );

    res.json({ success: true, levels: enriched });
  } catch (error) {
    res.status(500).json({ success: false, message: error.message });
  }
});

module.exports = router;