'use strict';

jest.mock('http-proxy-middleware', () => ({
  createProxyMiddleware: () => (req, res, next) => next(),
}));

const request = require('supertest');
const app     = require('../src/server');

describe('API Gateway', () => {
  it('GET / returns platform info', async () => {
    const res = await request(app).get('/');
    expect(res.statusCode).toBe(200);
    expect(res.body.name).toBe('DevOps Microservices Platform');
  });

  it('GET /health returns healthy', async () => {
    const res = await request(app).get('/health');
    expect(res.statusCode).toBe(200);
    expect(res.body.status).toBe('healthy');
    expect(res.body.service).toBe('api-gateway');
  });

  it('GET /ready returns ready', async () => {
    const res = await request(app).get('/ready');
    expect(res.statusCode).toBe(200);
    expect(res.body.ready).toBe(true);
  });

  it('GET /metrics returns prometheus metrics', async () => {
    const res = await request(app).get('/metrics');
    expect(res.statusCode).toBe(200);
    expect(res.text).toContain('http_requests_total');
  });

  it('GET /unknown returns 404', async () => {
    const res = await request(app).get('/unknown-path');
    expect(res.statusCode).toBe(404);
  });
});
