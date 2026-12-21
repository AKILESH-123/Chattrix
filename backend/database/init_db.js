
const mysql = require('mysql2/promise');
const fs = require('fs');
const path = require('path');

require('dotenv').config({
  path: path.join(__dirname, '../.env')
});

async function initDatabase() {
  const provider = (process.env.DB_PROVIDER || 'local').toLowerCase();

  if (!['local', 'tidb'].includes(provider)) {
    throw new Error(`Unsupported DB_PROVIDER: ${provider}`);
  }

  const isTiDB = provider === 'tidb';

  const host = process.env.DB_HOST || '127.0.0.1';
  const port = parseInt(
    process.env.DB_PORT || (isTiDB ? '4000' : '3306'),
    10
  );

  const user = process.env.DB_USER || 'root';
  const password = process.env.DB_PASSWORD || '';
  const database = process.env.DB_NAME || 'chattrix_db';

  let ssl;

  if (isTiDB) {
    const caPath = process.env.DB_SSL_CA;

    if (!caPath) {
      throw new Error('DB_SSL_CA is required for TiDB.');
    }

    const resolvedCaPath = path.resolve(
      path.join(__dirname, '../'),
      caPath
    );

    if (!fs.existsSync(resolvedCaPath)) {
      throw new Error('TiDB CA certificate not found.');
    }

    ssl = {
      ca: fs.readFileSync(resolvedCaPath, 'utf8'),
      rejectUnauthorized: true
    };
  }

  console.log(
    `[DB INIT] Connecting to ${provider} at ${host}:${port}...`
  );

  let connection;

  try {
    connection = await mysql.createConnection({
      host,
      port,
      user,
      password,
      database,
      multipleStatements: true,
      ...(isTiDB ? { ssl } : {})
    });

    console.log('[DB INIT] Connected successfully.');

    const schemaPath = path.join(__dirname, 'schema.sql');
    const schemaSql = fs.readFileSync(schemaPath, 'utf8');

    console.log('[DB INIT] Executing schema.sql...');
    await connection.query(schemaSql);

    console.log('[DB INIT] Schema created/verified successfully.');

    const seedPath = path.join(__dirname, 'seed.sql');

    if (fs.existsSync(seedPath)) {
      const seedSql = fs.readFileSync(seedPath, 'utf8');

      console.log('[DB INIT] Executing seed.sql...');
      await connection.query(seedSql);

      console.log('[DB INIT] Seeds applied successfully.');
    }

    console.log(`[DB INIT] Database ${database} is ready!`);

  } catch (error) {
    console.error('[DB INIT ERROR]', error.message);
    process.exitCode = 1;

  } finally {
    if (connection) {
      await connection.end();
    }
  }
}

if (require.main === module) {
  initDatabase();
}

module.exports = initDatabase;
