const pool = require('./src/config/database');

async function testConnection() {
  try {
    const [rows] = await pool.query(
      'SELECT VERSION() AS version, DATABASE() AS db'
    );

    console.log('TiDB Connected Successfully!');
    console.log(rows);
  } catch (error) {
    console.error('TiDB Connection Failed:', error.message);
  } finally {
    await pool.end();
  }
}

testConnection();
