'use strict';
// ==============================================================
// API Gateway — Node.js
// Routes: /api/users/* → user-service:8001
//         /api/products/* → product-service:8002
//         /api/notify/*  → notification-service:8003
// Features: rate limiting, request logging, health checks
// ==============================================================

const express      = require('express');
const httpProxy    = require('http-proxy-middleware');
const rateLimit    = require('express-rate-limit');
const morgan       = require('morgan');
const helmet       = require('helmet');
const cors         = require('cors');
const promClient   = require('prom-client');

const app  = express();
const PORT = process.env.PORT || 3000;

// ── Prometheus Metrics ────────────────────────────────────────
const register = new promClient.Registry();
promClient.collectDefaultMetrics({ register });

const httpRequestDuration = new promClient.Histogram({
  name: 'http_request_duration_seconds',
  help: 'Duration of HTTP requests in seconds',
  labelNames: ['method', 'route', 'status_code'],
  buckets: [0.01, 0.05, 0.1, 0.3, 0.5, 1, 2, 5],
  registers: [register],
});

const httpRequestTotal = new promClient.Counter({
  name: 'http_requests_total',
  help: 'Total number of HTTP requests',
  labelNames: ['method', 'route', 'status_code'],
  registers: [register],
});

// ── Middleware ────────────────────────────────────────────────
app.use(helmet());
app.use(cors());
app.use(express.json());
app.use(morgan('combined'));

// ── Metrics middleware ────────────────────────────────────────
app.use((req, res, next) => {
  const end = httpRequestDuration.startTimer();
  res.on('finish', () => {
    const labels = {
      method: req.method,
      route: req.path,
      status_code: res.statusCode,
    };
    end(labels);
    httpRequestTotal.inc(labels);
  });
  next();
});

// ── Rate Limiter ──────────────────────────────────────────────
const limiter = rateLimit({
  windowMs: 60 * 1000,
  max: 100,
  message: { error: 'Too many requests, please try again later.' },
  standardHeaders: true,
  legacyHeaders: false,
});
app.use('/api/', limiter);

// ── Service URLs from env ─────────────────────────────────────
const USER_SERVICE_URL         = process.env.USER_SERVICE_URL         || 'http://user-service:8001';
const PRODUCT_SERVICE_URL      = process.env.PRODUCT_SERVICE_URL      || 'http://product-service:8002';
const NOTIFICATION_SERVICE_URL = process.env.NOTIFICATION_SERVICE_URL || 'http://notification-service:8003';

// ── Proxy Routes ──────────────────────────────────────────────
const proxyOptions = (target) => ({
  target,
  changeOrigin: true,
  on: {
    error: (err, req, res) => {
      console.error(`Proxy error to ${target}:`, err.message);
      res.status(502).json({ error: 'Service temporarily unavailable' });
    },
  },
});

app.use('/api/users',    httpProxy.createProxyMiddleware(proxyOptions(USER_SERVICE_URL)));
app.use('/api/products', httpProxy.createProxyMiddleware(proxyOptions(PRODUCT_SERVICE_URL)));
app.use('/api/notify',   httpProxy.createProxyMiddleware(proxyOptions(NOTIFICATION_SERVICE_URL)));

// ── Health Check ──────────────────────────────────────────────
app.get('/health', (req, res) => {
  res.json({
    status: 'healthy',
    service: 'api-gateway',
    version: '1.0.0',
    timestamp: new Date().toISOString(),
    uptime: process.uptime(),
    services: {
      user_service:         USER_SERVICE_URL,
      product_service:      PRODUCT_SERVICE_URL,
      notification_service: NOTIFICATION_SERVICE_URL,
    },
  });
});

// ── Readiness probe ───────────────────────────────────────────
app.get('/ready', (req, res) => {
  res.json({ ready: true });
});

// ── Prometheus metrics endpoint ───────────────────────────────
app.get('/metrics', async (req, res) => {
  res.set('Content-Type', register.contentType);
  res.end(await register.metrics());
});

// ── API info ──────────────────────────────────────────────────
app.get('/', (req, res) => {
  res.json({
    name: 'DevOps Microservices Platform',
    version: '1.0.0',
    routes: {
      users:    '/api/users',
      products: '/api/products',
      notify:   '/api/notify',
    },
    docs: 'https://github.com/YOUR_USERNAME/devops-platform',
  });
});

// ── 404 ───────────────────────────────────────────────────────
app.use((req, res) => {
  res.status(404).json({ error: 'Route not found' });
});

// ── Start ─────────────────────────────────────────────────────
app.listen(PORT, () => {
  console.log(`[API Gateway] Running on port ${PORT}`);
  console.log(`[API Gateway] Metrics: http://localhost:${PORT}/metrics`);
});

module.exports = app;
