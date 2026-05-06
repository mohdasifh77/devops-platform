// ==============================================================
// server.test.js — Unit Tests (no real DB needed)
// ==============================================================
'use strict';

// Mock mysql2 BEFORE requiring server
jest.mock('mysql2/promise', () => ({
  createPool: () => ({
    query: jest.fn()
      .mockResolvedValueOnce([[{ id: 1, name: 'Test', description: 'desc', created_at: new Date() }]])
      .mockResolvedValueOnce([[]])
      .mockResolvedValue([[{ id: 1 }], { insertId: 1, affectedRows: 1 }]),
  }),
}));

const request = require('supertest');
const app = require('./server');

describe('GET /health', () => {
  it('returns 200 with status healthy', async () => {
    const res = await request(app).get('/health');
    expect(res.statusCode).toBe(200);
    expect(res.body).toHaveProperty('status');
  });
});

describe('GET /api', () => {
  it('returns 200 with API info', async () => {
    const res = await request(app).get('/api');
    expect(res.statusCode).toBe(200);
    expect(res.body).toHaveProperty('name');
  });
});

describe('GET /api/items', () => {
  it('returns 200 with data array', async () => {
    const res = await request(app).get('/api/items');
    expect(res.statusCode).toBe(200);
    expect(res.body.success).toBe(true);
    expect(Array.isArray(res.body.data)).toBe(true);
  });
});

describe('POST /api/items', () => {
  it('returns 400 when name is missing', async () => {
    const res = await request(app)
      .post('/api/items')
      .send({ description: 'no name' });
    expect(res.statusCode).toBe(400);
    expect(res.body.error).toBe('name is required');
  });
});

describe('404 handler', () => {
  it('returns 404 for unknown routes', async () => {
    const res = await request(app).get('/does-not-exist');
    expect(res.statusCode).toBe(404);
  });
});
