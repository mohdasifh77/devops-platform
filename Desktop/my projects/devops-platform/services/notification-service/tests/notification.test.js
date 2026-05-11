'use strict';
const request = require('supertest');
const app = require('../src/server');

describe('Notification Service', () => {
  it('GET /health returns healthy', async () => {
    const res = await request(app).get('/health');
    expect(res.statusCode).toBe(200);
    expect(res.body.status).toBe('healthy');
  });

  it('POST /api/notify/send with valid body → 201', async () => {
    const res = await request(app).post('/api/notify/send').send({
      type: 'email',
      recipient: 'test@example.com',
      subject: 'Test',
      message: 'Hello World',
    });
    expect(res.statusCode).toBe(201);
    expect(res.body.status).toBe('sent');
  });

  it('POST /api/notify/send missing fields → 400', async () => {
    const res = await request(app).post('/api/notify/send').send({ type: 'email' });
    expect(res.statusCode).toBe(400);
  });

  it('GET /api/notify/history returns list', async () => {
    const res = await request(app).get('/api/notify/history');
    expect(res.statusCode).toBe(200);
    expect(Array.isArray(res.body.notifications)).toBe(true);
  });
});
