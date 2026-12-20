const request = require('supertest');
const app = require('../src/app');
const pool = require('../src/config/database');

describe('Chattrix Backend API Endpoints', () => {
  let userToken = '';
  let adminToken = '';
  let testUserId = null;
  let conversationId = null;

  const uniqueEmail = `test_${Date.now()}@chattrix.com`;
  const uniqueUsername = `testuser_${Date.now()}`;

  afterAll(async () => {
    // Cleanup created test records
    if (testUserId) {
      await pool.query('DELETE FROM users WHERE id = ?', [testUserId]);
    }
    await pool.end();
  });

  test('GET /health should return 200 OK', async () => {
    const res = await request(app).get('/health');
    expect(res.statusCode).toBe(200);
    expect(res.body.status).toBe('ok');
  });

  test('POST /api/v1/auth/register should create a real user in MySQL', async () => {
    const res = await request(app)
      .post('/api/v1/auth/register')
      .send({
        email: uniqueEmail,
        password: 'Password@123',
        fullName: 'Test Suite User',
        username: uniqueUsername,
        about: 'Automated test profile'
      });

    expect(res.statusCode).toBe(201);
    expect(res.body.success).toBe(true);
    expect(res.body.data.user.email).toBe(uniqueEmail);
    expect(res.body.data.tokens.accessToken).toBeDefined();

    userToken = res.body.data.tokens.accessToken;
    testUserId = res.body.data.user.id;
  });

  test('POST /api/v1/auth/login should authenticate against hashed password in MySQL', async () => {
    const res = await request(app)
      .post('/api/v1/auth/login')
      .send({
        email: uniqueEmail,
        password: 'Password@123'
      });

    expect(res.statusCode).toBe(200);
    expect(res.body.success).toBe(true);
    expect(res.body.data.tokens.accessToken).toBeDefined();
  });

  test('GET /api/v1/users/me should return authenticated user profile from MySQL', async () => {
    const res = await request(app)
      .get('/api/v1/users/me')
      .set('Authorization', `Bearer ${userToken}`);

    expect(res.statusCode).toBe(200);
    expect(res.body.success).toBe(true);
    expect(res.body.data.user.email).toBe(uniqueEmail);
  });

  test('GET /api/v1/users/search should find users in database', async () => {
    const res = await request(app)
      .get(`/api/v1/users/search?q=${uniqueUsername.substring(0, 8)}`)
      .set('Authorization', `Bearer ${userToken}`);

    expect(res.statusCode).toBe(200);
    expect(res.body.success).toBe(true);
    expect(Array.isArray(res.body.data.users)).toBe(true);
  });

  test('POST /api/v1/admin/login should authenticate initial super admin', async () => {
    const res = await request(app)
      .post('/api/v1/admin/login')
      .send({
        email: 'admin@chattrix.com',
        password: 'Admin@123456'
      });

    expect(res.statusCode).toBe(200);
    expect(res.body.success).toBe(true);
    expect(res.body.data.token).toBeDefined();
    adminToken = res.body.data.token;
  });

  test('GET /api/v1/admin/dashboard should return real database telemetry', async () => {
    const res = await request(app)
      .get('/api/v1/admin/dashboard')
      .set('Authorization', `Bearer ${adminToken}`);

    expect(res.statusCode).toBe(200);
    expect(res.body.success).toBe(true);
    expect(res.body.data.metrics.totalUsers).toBeGreaterThanOrEqual(1);
  });
});
