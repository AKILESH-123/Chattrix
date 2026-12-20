const pool = require('../config/database');
const { v4: uuidv4 } = require('uuid');

class MediaController {
  // POST /api/v1/media/upload
  static async uploadFile(req, res, next) {
    try {
      const userId = req.user.userId;
      if (!req.file) {
        return res.status(400).json({ success: false, message: 'No file uploaded.' });
      }

      const file = req.file;
      const mediaUuid = uuidv4();
      
      let subfolder = 'documents';
      if (file.mimetype.startsWith('image/')) subfolder = 'images';
      else if (file.mimetype.startsWith('video/')) subfolder = 'videos';
      else if (file.mimetype.startsWith('audio/')) subfolder = 'audio';

      const storagePath = `/uploads/${subfolder}/${file.filename}`;
      const durationSeconds = req.body.duration ? parseInt(req.body.duration, 10) : null;

      const [result] = await pool.query(
        `INSERT INTO media_files 
         (uuid, uploaded_by, file_name, original_name, mime_type, file_size, storage_path, thumbnail_path, duration_seconds)
         VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)`,
        [
          mediaUuid,
          userId,
          file.filename,
          file.originalname,
          file.mimetype,
          file.size,
          storagePath,
          null, // thumbnail
          durationSeconds
        ]
      );

      return res.status(201).json({
        success: true,
        message: 'File uploaded successfully.',
        data: {
          media: {
            id: result.insertId,
            uuid: mediaUuid,
            fileName: file.filename,
            originalName: file.originalname,
            mimeType: file.mimetype,
            fileSize: file.size,
            url: storagePath,
            durationSeconds
          }
        }
      });
    } catch (error) {
      next(error);
    }
  }

  // POST /api/v1/media/register
  // Registers media uploaded to cloud storage (e.g. Firebase Storage)
  static async registerMedia(req, res, next) {
    try {
      const userId = req.user.userId;
      const {
        fileName,
        originalName,
        mimeType = 'application/octet-stream',
        fileSize = 0,
        downloadUrl,
        storagePath,
        durationSeconds = null
      } = req.body;

      if (!downloadUrl && !storagePath) {
        return res.status(400).json({ success: false, message: 'downloadUrl or storagePath is required.' });
      }

      const mediaUuid = uuidv4();
      const finalUrl = downloadUrl || storagePath;
      const finalFileName = fileName || originalName || `file_${Date.now()}`;
      const finalOriginalName = originalName || fileName || 'document';

      const [result] = await pool.query(
        `INSERT INTO media_files 
         (uuid, uploaded_by, file_name, original_name, mime_type, file_size, storage_path, thumbnail_path, duration_seconds)
         VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)`,
        [
          mediaUuid,
          userId,
          finalFileName,
          finalOriginalName,
          mimeType,
          fileSize,
          finalUrl,
          null,
          durationSeconds
        ]
      );

      return res.status(201).json({
        success: true,
        message: 'Media registered successfully.',
        data: {
          media: {
            id: result.insertId,
            uuid: mediaUuid,
            fileName: finalFileName,
            originalName: finalOriginalName,
            mimeType,
            fileSize,
            url: finalUrl,
            durationSeconds
          }
        }
      });
    } catch (error) {
      next(error);
    }
  }

  // GET /api/v1/media/conversation/:conversationId
  static async getConversationMedia(req, res, next) {
    try {
      const currentUserId = req.user.userId;
      const convId = req.params.conversationId;
      const type = req.query.type; // 'image', 'video', 'audio', 'document'

      // Check membership
      const [memberRows] = await pool.query(
        'SELECT id FROM conversation_members WHERE conversation_id = ? AND user_id = ? AND left_at IS NULL',
        [convId, currentUserId]
      );
      if (memberRows.length === 0) {
        return res.status(403).json({ success: false, message: 'Access denied.' });
      }

      let query = `
        SELECT mf.*, m.id as message_id, m.created_at as message_time, p.full_name as sender_name
        FROM media_files mf
        JOIN messages m ON m.media_id = mf.id
        JOIN users u ON m.sender_id = u.id
        JOIN user_profiles p ON u.id = p.user_id
        WHERE m.conversation_id = ? AND m.is_deleted = FALSE
      `;
      const params = [convId];

      if (type === 'media') {
        query += ` AND (mf.mime_type LIKE 'image/%' OR mf.mime_type LIKE 'video/%')`;
      } else if (type === 'document') {
        query += ` AND (mf.mime_type NOT LIKE 'image/%' AND mf.mime_type NOT LIKE 'video/%' AND mf.mime_type NOT LIKE 'audio/%')`;
      } else if (type === 'audio') {
        query += ` AND mf.mime_type LIKE 'audio/%'`;
      }

      query += ' ORDER BY mf.created_at DESC';

      const [mediaList] = await pool.query(query, params);

      return res.status(200).json({
        success: true,
        data: { media: mediaList }
      });
    } catch (error) {
      next(error);
    }
  }
}

module.exports = MediaController;
