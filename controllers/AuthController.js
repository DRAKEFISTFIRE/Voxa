const jwt = require('jsonwebtoken');
const User = require('../models/User');
const Achievement = require('../models/Achievement');

// Generar JWT
const signToken = (id) => {
  return jwt.sign({ id }, process.env.JWT_SECRET, {
    expiresIn: process.env.JWT_EXPIRES_IN || '7d',
  });
};

// Respuesta estándar con token
const sendTokenResponse = (user, statusCode, res) => {
  const token = signToken(user._id);
  res.status(statusCode).json({
    success: true,
    token,
    user,
  });
};

// ─── POST /api/auth/register ──────────────────────────────────────────────────
exports.register = async (req, res) => {
  try {
    const { name, email, password, germanLevel } = req.body;

    // Comprobar si el email ya existe
    const existing = await User.findOne({ email });
    if (existing) {
      return res.status(400).json({ success: false, message: 'El email ya está en uso' });
    }

    const user = await User.create({ name, email, password, germanLevel });

    // Desbloquear logro de bienvenida si existe
    const welcomeAchievement = await Achievement.findOne({ key: 'welcome' });
    if (welcomeAchievement) {
      user.achievements.push({ achievement: welcomeAchievement._id });
      user.xp += welcomeAchievement.xpReward;
      await user.save();
    }

    sendTokenResponse(user, 201, res);
  } catch (error) {
    res.status(500).json({ success: false, message: error.message });
  }
};

// ─── POST /api/auth/login ─────────────────────────────────────────────────────
exports.login = async (req, res) => {
  try {
    const { email, password } = req.body;

    // Buscar usuario con password (select: false lo excluye por defecto)
    const user = await User.findOne({ email }).select('+password');
    if (!user) {
      return res.status(401).json({ success: false, message: 'Credenciales incorrectas' });
    }

    const isMatch = await user.comparePassword(password);
    if (!isMatch) {
      return res.status(401).json({ success: false, message: 'Credenciales incorrectas' });
    }

    // Actualizar último login
    user.lastLogin = new Date();
    await user.save({ validateBeforeSave: false });

    sendTokenResponse(user, 200, res);
  } catch (error) {
    res.status(500).json({ success: false, message: error.message });
  }
};

// ─── GET /api/auth/me ─────────────────────────────────────────────────────────
exports.getMe = async (req, res) => {
  try {
    const user = await User.findById(req.user.id)
      .populate('achievements.achievement')
      .populate('completedLessons.lesson', 'title emoji levelCode');

    res.json({ success: true, user });
  } catch (error) {
    res.status(500).json({ success: false, message: error.message });
  }
};

// ─── PATCH /api/auth/update-profile ──────────────────────────────────────────
exports.updateProfile = async (req, res) => {
  try {
    const { name, germanLevel } = req.body;
    const user = await User.findByIdAndUpdate(
      req.user.id,
      { name, germanLevel },
      { new: true, runValidators: true }
    );
    res.json({ success: true, user });
  } catch (error) {
    res.status(500).json({ success: false, message: error.message });
  }
};