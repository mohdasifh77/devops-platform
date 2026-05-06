// ==============================================================
// server.js — Production Express API Server
// ==============================================================
'use strict';

const express    = require('express');
const mysql      = require('mysql2/promise');
const helmet     = require('helmet');
const morgan     = require('morgan');
const cors       = require('cors');

const app  = express();
const PORT = process.env.PORT || 3000;

// ── Middleware ────────────────────────────────────────────────
app.use(helmet());
app.use(cors());
app.use(express.json({ limit: '10kb' }));
app.use(morgan('combined'));

// ── DB Connection Pool ────────────────────────────────────────
const pool = mysql.createPool({
  host:               process.env.DB_HOST,
  user:               process.env.DB_USER,
  password:           process.env.DB_PASSWORD,
  database:           process.env.DB_NAME,
  connectionLimit:    10,
  waitForConnections: true,
  queueLimit:         0,
});

// ── Routes ────────────────────────────────────────────────────

// Health check endpoint (used by ALB)
app.get('/health', async (req, res) => {
  try {
    await pool.query('SELECT 1');
    res.status(200).json({
      status: 'healthy',
      timestamp: new Date().toISOString(),
      environment: process.env.NODE_ENV,
      version: process.env.npm_package_version || '1.0.0',
    });
  } catch (err) {
    res.status(503).json({ status: 'unhealthy', error: err.message });
  }
});

// API info
app.get('/api', (req, res) => {
  res.json({
    name:    'AWS DevOps Demo API',
    version: '1.0.0',
    env:     process.env.NODE_ENV,
  });
});

// List all items
app.get('/api/items', async (req, res) => {
  try {
    const [rows] = await pool.query(
      'SELECT * FROM items ORDER BY created_at DESC LIMIT 50'
    );
    res.json({ success: true, data: rows });
  } catch (err) {
    console.error('GET /api/items error:', err);
    res.status(500).json({ success: false, error: 'Internal server error' });
  }
});

// Create item
app.post('/api/items', async (req, res) => {
  const { name, description } = req.body;
  if (!name) {
    return res.status(400).json({ success: false, error: 'name is required' });
  }
  try {
    const [result] = await pool.query(
      'INSERT INTO items (name, description, created_at) VALUES (?, ?, NOW())',
      [name, description || '']
    );
    res.status(201).json({ success: true, id: result.insertId });
  } catch (err) {
    console.error('POST /api/items error:', err);
    res.status(500).json({ success: false, error: 'Internal server error' });
  }
});

// Delete item
app.delete('/api/items/:id', async (req, res) => {
  const { id } = req.params;
  try {
    const [result] = await pool.query('DELETE FROM items WHERE id = ?', [id]);
    if (result.affectedRows === 0) {
      return res.status(404).json({ success: false, error: 'Not found' });
    }
    res.json({ success: true });
  } catch (err) {
    res.status(500).json({ success: false, error: 'Internal server error' });
  }
});

// 404 handler
app.use((req, res) => {
  res.status(404).json({ success: false, error: 'Route not found' });
});

// Error handler
app.use((err, req, res, next) => {
  console.error(err.stack);
  res.status(500).json({ success: false, error: 'Internal server error' });
});

// ── Start ─────────────────────────────────────────────────────
app.listen(PORT, () => {
  console.log(`[${process.env.NODE_ENV}] Server running on port ${PORT}`);
});

module.exports = app;
