const User = require('../models/User');
const Achievement = require('../models/Achievement');

// ─── GET /api/game/leaderboard ────────────────────────────────────────────────
// Top 20 usuarios por XP semanal (para ligas) o total
exports.getLeaderboard = async (req, res) => {
  try {
    const { type = 'weekly' } = req.query;
    const sortField = type === 'weekly' ? { weeklyXp: -1 } : { xp: -1 };

    const users = await User.find({ isActive: true })
      .sort(sortField)
      .limit(20)
      .select('name avatar xp weeklyXp league streak stats germanLevel');

    // Posición del usuario actual
    const allUsers = await User.find({ isActive: true }).sort(sortField).select('_id');
    const myPosition = allUsers.findIndex(
      (u) => u._id.toString() === req.user.id
    ) + 1;

    res.json({
      success: true,
      leaderboard: users.map((u, i) => ({
        rank: i + 1,
        name: u.name,
        avatar: u.avatar,
        xp: type === 'weekly' ? u.weeklyXp : u.xp,
        league: u.league,
        streak: u.streak.current,
        germanLevel: u.germanLevel,
        isMe: u._id.toString() === req.user.id,
      })),
      myRank: myPosition,
    });
  } catch (error) {
    res.status(500).json({ success: false, message: error.message });
  }
};

// ─── GET /api/game/achievements ───────────────────────────────────────────────
// Todos los logros con estado (desbloqueado o no) para el usuario
exports.getAchievements = async (req, res) => {
  try {
    const allAchievements = await Achievement.find({ isActive: true }).sort({ order: 1 });
    const user = await User.findById(req.user.id).populate('achievements.achievement');

    const unlockedIds = user.achievements.map((a) =>
      a.achievement?._id?.toString()
    );

    const enriched = allAchievements.map((ach) => {
      const unlocked = unlockedIds.includes(ach._id.toString());
      const userAch = user.achievements.find(
        (a) => a.achievement?._id?.toString() === ach._id.toString()
      );
      return {
        ...ach.toJSON(),
        unlocked,
        unlockedAt: userAch?.unlockedAt ?? null,
      };
    });

    res.json({ success: true, achievements: enriched });
  } catch (error) {
    res.status(500).json({ success: false, message: error.message });
  }
};

// ─── GET /api/game/stats ──────────────────────────────────────────────────────
// Stats completas del usuario para la pantalla de perfil
exports.getStats = async (req, res) => {
  try {
    const user = await User.findById(req.user.id);

    res.json({
      success: true,
      stats: {
        xp: user.xp,
        gems: user.gems,
        lives: user.lives,
        streak: user.streak,
        league: user.league,
        weeklyXp: user.weeklyXp,
        appLevel: user.appLevel,
        xpToNextLevel: user.xpToNextLevel,
        accuracy: user.accuracy,
        ...user.stats,
      },
    });
  } catch (error) {
    res.status(500).json({ success: false, message: error.message });
  }
};

// ─── POST /api/game/buy-lives ─────────────────────────────────────────────────
// Comprar vidas con gemas
exports.buyLives = async (req, res) => {
  try {
    const LIVES_COST = 5; // gemas por vida
    const user = await User.findById(req.user.id);

    if (user.lives >= 5) {
      return res.status(400).json({ success: false, message: 'Ya tienes todas las vidas' });
    }
    if (user.gems < LIVES_COST) {
      return res.status(400).json({ success: false, message: 'No tienes suficientes gemas' });
    }

    user.gems -= LIVES_COST;
    user.lives = 5;
    await user.save();

    res.json({ success: true, lives: user.lives, gems: user.gems });
  } catch (error) {
    res.status(500).json({ success: false, message: error.message });
  }
};