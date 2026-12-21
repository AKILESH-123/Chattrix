
const mysql = require('mysql2/promise');
const path = require('path');
const fs = require('fs');

require('dotenv').config({
  path: path.join(__dirname, '../../.env')
});

const provider = (process.env.DB_PROVIDER || 'local').toLowerCase();

const isTiDB = provider === 'tidb';

if (!['local', 'tidb'].includes(provider)) {
  throw new Error(`[DB CONFIG] Unsupported DB_PROVIDER: ${provider}`);
}

const dbHost = process.env.DB_HOST || '127.0.0.1';
const dbPort = parseInt(
  process.env.DB_PORT || (isTiDB ? '4000' : '3306'),
  10
);
const dbName = process.env.DB_NAME || 'chattrix_db';

let ssl;

if (isTiDB) {
  const caPath = process.env.DB_SSL_CA;

  if (!caPath) {
    throw new Error('[DB CONFIG] DB_SSL_CA is required for TiDB.');
  }

  const resolvedCaPath = path.resolve(
    path.join(__dirname, '../../'),
    caPath
  );

  if (!fs.existsSync(resolvedCaPath)) {
    throw new Error('[DB CONFIG] TiDB CA certificate not found.');
  }

  ssl = {
    ca: fs.readFileSync(resolvedCaPath, 'utf8'),
    minVersion: 'TLSv1.2',
    rejectUnauthorized: true
  };
}

const pool = mysql.createPool({
  host: dbHost,
  port: dbPort,
  user: process.env.DB_USER || 'root',
  password: process.env.DB_PASSWORD || '',
  database: dbName,

  waitForConnections: true,
  connectionLimit: parseInt(
    process.env.DB_CONNECTION_LIMIT || '10',
    10
  ),
  queueLimit: 0,

  enableKeepAlive: true,
  keepAliveInitialDelay: 0,

  timezone: 'Z',
  dateStrings: false,

  ...(isTiDB ? { ssl } : {})
});

// Verify database connectivity.
pool.getConnection()
  .then(connection => {
    console.log(
      `[${isTiDB ? 'TiDB Cloud' : 'MySQL'}] Connection pool established.`,
      `Database: ${dbName}`
    );

    connection.release();
  })
  .catch(err => {
    console.error(
      `[${isTiDB ? 'TiDB Cloud' : 'MySQL'} ERROR]`,
      err.message
    );
  });

module.exports = pool;
