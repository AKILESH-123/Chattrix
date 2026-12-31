const express = require('express');
const cors = require('cors');
const helmet = require('helmet');
const rateLimit = require('express-rate-limit');
const path = require('path');

// Routes
const authRoutes = require('./routes/auth.routes');
const userRoutes = require('./routes/user.routes');
const conversationRoutes = require('./routes/conversation.routes');
const messageRoutes = require('./routes/message.routes');
const mediaRoutes = require('./routes/media.routes');
const callRoutes = require('./routes/call.routes');
const contactRoutes = require('./routes/contact.routes');
const notificationRoutes = require('./routes/notification.routes');
const reportRoutes = require('./routes/report.routes');
const adminRoutes = require('./routes/admin.routes');
const gameRoutes = require('./routes/game.routes');

// Middleware
const errorHandler = require('./middleware/error.middleware');

const app = express();

// Trust Render's reverse proxy so express-rate-limit reads client IP from X-Forwarded-For
app.set('trust proxy', 1);

// Security Headers with CORS friendly policy
app.use(helmet({
  crossOriginResourcePolicy: { policy: "cross-origin" }
}));

// Fully permissive CORS for development and clients (Flutter Web, Mobile, React Admin)
app.use(cors({
  origin: '*',
  credentials: false,
  methods: ['GET', 'POST', 'PUT', 'DELETE', 'OPTIONS', 'PATCH'],
  allowedHeaders: ['Content-Type', 'Authorization', 'X-Requested-With', 'Accept', 'Origin']
}));

// Rate Limiting
const generalLimiter = rateLimit({
  windowMs: 15 * 60 * 1000,
  max: 2000,
  standardHeaders: true,
  legacyHeaders: false,
  message: { success: false, message: 'Too many requests, please try again later.' }
});
app.use('/api/', generalLimiter);

// Body Parsers
app.use(express.json({ limit: '10mb' }));
app.use(express.urlencoded({ extended: true, limit: '10mb' }));

// Static Uploads Serving
app.use('/uploads', express.static(path.join(__dirname, '../uploads')));

// Health check
app.get('/health', (req, res) => {
  res.status(200).json({ status: 'ok', time: new Date().toISOString() });
});

// Public App Version Check Endpoint (used by Flutter in-app updater)
const pool = require('./config/database');
const handleAppVersion = async (req, res, next) => {
  try {
    const [rows] = await pool.query(
      `SELECT version_name, build_number, minimum_supported_version,
              minimum_supported_build_number, download_url, release_notes,
              force_update, release_date
       FROM app_releases
       WHERE is_active = TRUE
       ORDER BY build_number DESC
       LIMIT 1`
    );
    if (rows.length === 0) {
      return res.status(200).json({
        success: true,
        latestVersion: '1.0.0',
        latestBuildNumber: 1,
        minimumSupportedVersion: '1.0.0',
        minimumSupportedBuildNumber: 1,
        downloadUrl: '',
        releaseNotes: [],
        forceUpdate: false,
        releaseDate: null
      });
    }
    const r = rows[0];
    let notes = r.release_notes || [];
    if (typeof notes === 'string') {
      try { notes = JSON.parse(notes); } catch { notes = [notes]; }
    }
    return res.status(200).json({
      success: true,
      latestVersion: r.version_name,
      latestBuildNumber: Number(r.build_number),
      minimumSupportedVersion: r.minimum_supported_version,
      minimumSupportedBuildNumber: Number(r.minimum_supported_build_number),
      downloadUrl: r.download_url,
      releaseNotes: Array.isArray(notes) ? notes : [],
      forceUpdate: Boolean(r.force_update),
      releaseDate: r.release_date
    });
  } catch (err) {
    next(err);
  }
};
app.get('/api/app/version', handleAppVersion);
app.get('/api/v1/app/version', handleAppVersion);
app.get('/api/v1/app/releases/latest', handleAppVersion);
app.get('/api/v1/app/releases/:version', async (req, res, next) => {
  try {
    const version = String(req.params.version || '').trim().replace(/^v/i, '');
    const [rows] = await pool.query(
      `SELECT version_name, build_number, minimum_supported_version,
              minimum_supported_build_number, download_url, release_notes,
              force_update, release_date
       FROM app_releases
       WHERE version_name = ?
       ORDER BY build_number DESC
       LIMIT 1`,
      [version]
    );
    if (rows.length === 0) {
      return res.status(404).json({ success: false, message: `Release ${version} not found.` });
    }
    const r = rows[0];
    let notes = r.release_notes || [];
    if (typeof notes === 'string') {
      try { notes = JSON.parse(notes); } catch { notes = [notes]; }
    }
    return res.status(200).json({
      success: true,
      data: {
        latest_version: r.version_name,
        version_code: Number(r.build_number),
        minimum_supported_version: r.minimum_supported_version,
        minimum_supported_build_number: Number(r.minimum_supported_build_number),
        apk_url: r.download_url,
        release_notes: Array.isArray(notes) ? notes : [],
        force_update: Boolean(r.force_update),
        release_date: r.release_date
      }
    });
  } catch (err) {
    next(err);
  }
});

// API Routes
app.use('/api/v1/auth', authRoutes);
app.use('/api/v1/users', userRoutes);
app.use('/api/v1/conversations', conversationRoutes);
app.use('/api/v1/messages', messageRoutes);
app.use('/api/v1/media', mediaRoutes);
app.use('/api/v1/calls', callRoutes);
app.use('/api/v1/contacts', contactRoutes);
app.use('/api/v1/notifications', notificationRoutes);
app.use('/api/v1/reports', reportRoutes);
app.use('/api/v1/admin', adminRoutes);
app.use('/api/v1/games', gameRoutes);

// Authenticated Mobile Navbar Configuration Endpoint
const authMiddleware = require('./middleware/auth.middleware');
const NavbarController = require('./controllers/navbar.controller');
app.get('/api/v1/navbar/config', authMiddleware, NavbarController.getPublicConfig);

// 404 Route Handler
app.use((req, res, next) => {
  res.status(404).json({
    success: false,
    message: `Endpoint ${req.method} ${req.originalUrl} not found.`,
    code: 'ROUTE_NOT_FOUND'
  });
});

// Central Error Handler
app.use(errorHandler);

module.exports = app;
