const mysql = require('mysql2/promise');
const fs = require('fs');
const path = require('path');
require('dotenv').config({ path: path.join(__dirname, '../.env') });

async function initDatabase() {
  const host = process.env.DB_HOST || '127.0.0.1';
  const port = parseInt(process.env.DB_PORT || '3306', 10);
  const user = process.env.DB_USER || 'root';
  const password = process.env.DB_PASSWORD !== undefined ? process.env.DB_PASSWORD : '2009';
  const database = process.env.DB_NAME || 'chattrix_db';

  console.log(`[DB INIT] Connecting to MySQL server at ${host}:${port} as ${user}...`);

  let connection;
  try {
    connection = await mysql.createConnection({
      host,
      port,
      user,
      password,
      multipleStatements: true
    });
    console.log('[DB INIT] Successfully connected to MySQL server.');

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

    console.log(`[DB INIT] Database ${database} initialized and ready!`);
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
