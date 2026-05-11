'use strict';
// ==============================================================
// Notification Service — Node.js
// Handles: webhook notifications, event logging
// ==============================================================

const express    = require('express');
const morgan     = require('morgan');
const promClient = require('prom-client');

const app  = express();
const PORT = process.env.PORT || 8003;

const register = new promClient.Registry();
promClient.collectDefaultMetrics({ register });

const notificationsTotal = new promClient.Counter({
  name: 'notifications_sent_total',
  help: 'Total notifications sent',
  labelNames: ['type', 'status'],
  registers: [register],
});

app.use(express.json());
app.use(morgan('combined'));

// In-memory notification log
const notifications = [];

app.get('/health', (req, res) => {
  res.json({
    status: 'healthy',
    service: 'notification-service',
    version: '1.0.0',
    notifications_sent: notifications.length,
    timestamp: new Date().toISOString(),
  });
});

app.get('/ready', (req, res) => res.json({ ready: true }));

app.post('/api/notify/send', (req, res) => {
  const { type = 'email', recipient, subject, message } = req.body;
  if (!recipient || !message) {
    return res.status(400).json({ error: 'recipient and message are required' });
  }
  const notification = {
    id: `notif-${Date.now()}`,
    type, recipient, subject, message,
    status: 'sent',
    sent_at: new Date().toISOString(),
  };
  notifications.push(notification);
  notificationsTotal.inc({ type, status: 'sent' });
  console.log(`[Notification] Sent ${type} to ${recipient}`);
  res.status(201).json(notification);
});

app.get('/api/notify/history', (req, res) => {
  res.json({ notifications: notifications.slice(-50), total: notifications.length });
});

app.get('/metrics', async (req, res) => {
  res.set('Content-Type', register.contentType);
  res.end(await register.metrics());
});

app.listen(PORT, () => console.log(`[Notification Service] Running on port ${PORT}`));
module.exports = app;
