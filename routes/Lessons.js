const express = require('express');
const router = express.Router();
const { getLessons, getLessonById, completeLesson } = require('../controllers/lessonController');
const { protect } = require('../middleware/auth');

router.use(protect); // Todas las rutas de lecciones requieren auth

router.get('/', getLessons);                          // GET  /api/lessons?levelCode=A1
router.get('/:id', getLessonById);                   // GET  /api/lessons/:id
router.post('/:id/complete', completeLesson);        // POST /api/lessons/:id/complete

module.exports = router;