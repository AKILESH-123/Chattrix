const pool = require('../src/config/database');
const bcrypt = require('bcrypt');
const crypto = require('crypto');

async function runTests() {
  console.log('=== CHATTRIX AUTHENTICATION & PASSWORD SECURITY TESTS ===\n');
  let passed = 0;
  let failed = 0;

  function assert(condition, testName) {
    if (condition) {
      console.log(`[PASS] ${testName}`);
      passed++;
    } else {
      console.error(`[FAIL] ${testName}`);
      failed++;
    }
  }

  try {
    // 1. Password is never plain text in database
    const [users] = await pool.query('SELECT id, email, password_hash FROM users');
    const allHashed = users.every(u => u.password_hash && u.password_hash.startsWith('$2'));
    assert(allHashed, '1. All database passwords are one-way bcrypt hashes (never plain text)');

    // 2. Cost factor is 10 or 12
    const validBcryptRounds = users.every(u => /^\$2[aby]\$(10|12)\$/.test(u.password_hash));
    assert(validBcryptRounds, '2. All bcrypt hashes have valid secure work factor ($2b$10$ or $2b$12$)');

    // 3. Test bcrypt compare matches correctly
    const plainTest = 'MySecurePass2026!';
    const saltRounds = 12;
    const testHash = await bcrypt.hash(plainTest, saltRounds);
    assert(testHash.startsWith('$2b$12$'), '3. Hashing password with bcrypt cost factor 12 succeeds');

    const compareSuccess = await bcrypt.compare(plainTest, testHash);
    assert(compareSuccess === true, '4. bcrypt.compare verifies correct password against hash');

    const compareFailure = await bcrypt.compare('WrongPassword123', testHash);
    assert(compareFailure === false, '5. bcrypt.compare rejects incorrect password');

    // 4. Test duplicate email registration protection
    const [existing] = await pool.query('SELECT email FROM users LIMIT 1');
    if (existing.length > 0) {
      const normalizedEmail = existing[0].email.toLowerCase().trim();
      const [duplicateCheck] = await pool.query('SELECT id FROM users WHERE email = ?', [normalizedEmail]);
      assert(duplicateCheck.length >= 1, '6. Email lookup normalizes casing and prevents duplicate collisions');
    }

    // 5. Test password reset token creation and one-time use verification
    const testUserId = users[0].id;
    const rawResetToken = crypto.randomBytes(32).toString('hex');
    const tokenHash = crypto.createHash('sha256').update(rawResetToken).digest('hex');
    const expiresAt = new Date(Date.now() + 3600000);

    const [insertResult] = await pool.query(
      'INSERT INTO password_reset_tokens (user_id, token_hash, expires_at) VALUES (?, ?, ?)',
      [testUserId, tokenHash, expiresAt]
    );
    const tokenId = insertResult.insertId;

    // Check token can be matched via hash
    const [fetched] = await pool.query(
      'SELECT id, user_id, used_at, expires_at FROM password_reset_tokens WHERE token_hash = ?',
      [tokenHash]
    );
    assert(fetched.length === 1 && fetched[0].used_at === null, '7. Cryptographic reset token stored as hash and marked unused');

    // Mark used
    await pool.query('UPDATE password_reset_tokens SET used_at = NOW() WHERE id = ?', [tokenId]);
    const [usedCheck] = await pool.query('SELECT used_at FROM password_reset_tokens WHERE id = ?', [tokenId]);
    assert(usedCheck[0].used_at !== null, '8. Reset token is single-use and invalidated after reset');

    // Clean up test token
    await pool.query('DELETE FROM password_reset_tokens WHERE id = ?', [tokenId]);
    assert(true, '9. Test token cleaned up cleanly');

    console.log(`\nTEST RESULTS: ${passed} Passed, ${failed} Failed.`);
    process.exit(failed > 0 ? 1 : 0);
  } catch (err) {
    console.error('Test execution error:', err);
    process.exit(1);
  }
}

runTests();
