const mysql = require('mysql2/promise');
const path = require('path');
require('dotenv').config({ path: path.join(__dirname, '../../.env') });

const pool = mysql.createPool({
  host: process.env.DB_HOST || '127.0.0.1',
  port: parseInt(process.env.DB_PORT || '3306', 10),
  user: process.env.DB_USER || 'root',
  password: process.env.DB_PASSWORD !== undefined ? process.env.DB_PASSWORD : 'root',
  database: process.env.DB_NAME || 'chattrix_db',
  waitForConnections: true,
  connectionLimit: parseInt(process.env.DB_CONNECTION_LIMIT || '20', 10),
  queueLimit: 0,
  enableKeepAlive: true,
  keepAliveInitialDelay: 0,
  timezone: 'Z',
  dateStrings: false
});

pool.getConnection()
  .then(connection => {
    console.log('[MySQL] Connection pool successfully established to database:', process.env.DB_NAME || 'chattrix_db');
    connection.release();
  })
  .catch(err => {
    console.error('[MySQL ERROR] Failed to connect to MySQL database:', err.message);
  });

module.exports = pool;
