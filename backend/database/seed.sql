-- ==========================================================
-- CHATTRIX INITIAL SYSTEM SEEDS
-- Inserts default system settings
-- ==========================================================

USE `chattrix_db`;

INSERT INTO `system_settings` (`setting_key`, `setting_value`, `description`)
VALUES
('max_upload_size_mb', '50', 'Maximum allowed upload size in megabytes'),
('allowed_image_types', 'image/jpeg,image/png,image/webp,image/gif', 'Allowed MIME types for images'),
('allowed_video_types', 'video/mp4,video/quicktime,video/webm,video/3gpp', 'Allowed MIME types for video'),
('allowed_audio_types', 'audio/mpeg,audio/wav,audio/aac,audio/ogg,audio/m4a,audio/webm', 'Allowed MIME types for audio/voice notes'),
('allowed_doc_types', 'application/pdf,application/msword,application/vnd.openxmlformats-officedocument.wordprocessingml.document,application/vnd.ms-excel,application/vnd.openxmlformats-officedocument.spreadsheetml.sheet,application/vnd.ms-powerpoint,application/vnd.openxmlformats-officedocument.presentationml.presentation,text/plain', 'Allowed document MIME types'),
('maintenance_mode', 'false', 'Enable or disable system-wide maintenance mode'),
('allow_registrations', 'true', 'Allow new user registrations'),
('max_group_members', '256', 'Maximum number of participants allowed in a group')
ON DUPLICATE KEY UPDATE `setting_value` = VALUES(`setting_value`);
