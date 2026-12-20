const multer = require('multer');
const path = require('path');
const fs = require('fs');
const { v4: uuidv4 } = require('uuid');

const uploadBaseDir = path.join(__dirname, '../../uploads');

// Ensure directories exist
['avatars', 'images', 'videos', 'audio', 'documents'].forEach(folder => {
  const dirPath = path.join(uploadBaseDir, folder);
  if (!fs.existsSync(dirPath)) {
    fs.mkdirSync(dirPath, { recursive: true });
  }
});

const storage = multer.diskStorage({
  destination: function (req, file, cb) {
    let subfolder = 'documents';
    if (file.fieldname === 'avatar' || req.query.type === 'avatar') {
      subfolder = 'avatars';
    } else if (file.mimetype.startsWith('image/')) {
      subfolder = 'images';
    } else if (file.mimetype.startsWith('video/')) {
      subfolder = 'videos';
    } else if (file.mimetype.startsWith('audio/')) {
      subfolder = 'audio';
    }
    cb(null, path.join(uploadBaseDir, subfolder));
  },
  filename: function (req, file, cb) {
    const ext = path.extname(file.originalname).toLowerCase();
    const uniqueName = `${uuidv4()}${ext}`;
    cb(null, uniqueName);
  }
});

const fileFilter = (req, file, cb) => {
  // Disallow executable files
  const disallowedExts = ['.exe', '.bat', '.cmd', '.sh', '.msi', '.vbs', '.js', '.bin'];
  const ext = path.extname(file.originalname).toLowerCase();
  if (disallowedExts.includes(ext)) {
    return cb(new Error('Executable or dangerous file types are not allowed.'), false);
  }
  cb(null, true);
};

const upload = multer({
  storage: storage,
  limits: {
    fileSize: 50 * 1024 * 1024 // 50 MB
  },
  fileFilter: fileFilter
});

module.exports = upload;
