const express = require('express');
const router = express.Router();
const { getLeaderboard, getAchievements, getStats, buyLives } = require('../controllers/gamificationController');
const { protect } = require('../middleware/auth');

router.use(protect);

router.get('/leaderboard', getLeaderboard);   // GET  /api/game/leaderboard?type=weekly
router.get('/achievements', getAchievements); // GET  /api/game/achievements
router.get('/stats', getStats);               // GET  /api/game/stats
router.post('/buy-lives', buyLives);          // POST /api/game/buy-lives

module.exports = router;