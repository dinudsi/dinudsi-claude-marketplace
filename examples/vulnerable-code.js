// Example vulnerable code for testing security reviewer
// This file demonstrates common security issues that should be detected

const express = require('express');
const mysql = require('mysql');
const jwt = require('jsonwebtoken');
const crypto = require('crypto');

const app = express();

// ❌ VULNERABLE: Hardcoded credentials
const DB_PASSWORD = "super_secret_123"; // Hardcoded secret
const API_KEY = "sk-1234567890abcdef"; // API key exposed
const JWT_SECRET = "my_jwt_secret_key"; // Weak secret

// ❌ VULNERABLE: SQL Injection
app.get('/users', (req, res) => {
  const userId = req.query.id;
  const query = `SELECT * FROM users WHERE id = ${userId}`;
  connection.query(query, (err, result) => {
    res.json(result);
  });
});

// ❌ VULNERABLE: Command Injection
app.post('/ping', (req, res) => {
  const host = req.body.host;
  const { exec } = require('child_process');
  exec(`ping -c 3 ${host}`, (err, stdout) => {
    res.send(stdout);
  });
});

// ❌ VULNERABLE: Weak crypto
app.post('/hash', (req, res) => {
  const password = req.body.password;
  const hash = crypto.createHash('md5').update(password).digest('hex'); // MD5 is broken!
  res.json({ hash });
});

// ❌ VULNERABLE: No rate limiting
app.post('/login', (req, res) => {
  const { username, password } = req.body;
  // No rate limiting - brute force possible
  validateAndLogin(username, password);
});

// ❌ VULNERABLE: XSS
app.get('/search', (req, res) => {
  const query = req.query.q;
  res.send(`<div>You searched for: ${query}</div>`); // Reflected XSS
});

// ❌ VULNERABLE: Path Traversal
app.get('/files', (req, res) => {
  const filename = req.query.file;
  res.sendFile(`/uploads/${filename}`); // Path traversal possible
});

// ❌ VULNERABLE: JWT none algorithm
app.post('/verify', (req, res) => {
  const token = req.body.token;
  jwt.verify(token, { algorithm: 'none' }); // Algorithm confusion
});

// ❌ VULNERABLE: SSRF
app.get('/fetch', async (req, res) => {
  const url = req.query.url;
  const response = await fetch(url); // SSRF - attacker can access internal services
  res.json(await response.json());
});

// ❌ VULNERABLE: Mass Assignment
app.put('/user/:id', (req, res) => {
  const userData = req.body;
  // No filtering - attacker can set isAdmin=true
  db.update('users', { id: req.params.id, ...userData });
  res.json({ success: true });
});

// ❌ VULNERABLE: CORS misconfiguration
app.use((req, res, next) => {
  res.header('Access-Control-Allow-Origin', '*'); // Any origin allowed
  res.header('Access-Control-Allow-Credentials', 'true');
  next();
});

// ❌ VULNERABLE: Information disclosure
app.use((err, req, res, next) => {
  console.error(err.stack);
  res.status(500).send({
    error: err.message,
    stack: err.stack, // Full stack trace exposed
    database: process.env.DB_CONNECTION_STRING // Env leak
  });
});

module.exports = app;