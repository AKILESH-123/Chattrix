const pool = require('../config/database');

class ReportController {
  // POST /api/v1/reports
  static async createReport(req, res, next) {
    try {
      const reporterId = req.user.userId;
      const { reportedUserId, messageId, reason, description } = req.body;

      if (!reportedUserId || !reason) {
        return res.status(400).json({
          success: false,
          message: 'reportedUserId and reason are required.'
        });
      }

      const [result] = await pool.query(
        `INSERT INTO reports (reporter_id, reported_user_id, message_id, reason, description, status)
         VALUES (?, ?, ?, ?, ?, 'PENDING')`,
        [reporterId, reportedUserId, messageId || null, reason, description || null]
      );

      return res.status(201).json({
        success: true,
        message: 'Report submitted for review. Thank you.',
        data: { reportId: result.insertId }
      });
    } catch (error) {
      next(error);
    }
  }
}

module.exports = ReportController;
