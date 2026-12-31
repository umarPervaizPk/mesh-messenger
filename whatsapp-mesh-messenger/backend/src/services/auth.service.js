const bcrypt = require('bcryptjs');
const jwt = require('jsonwebtoken');
const { v4: uuidv4 } = require('uuid');
const pool = require('../config/db');
const { RedisClient } = require('../services/redis.service');

const JWT_SECRET = process.env.JWT_SECRET || 'dev-secret-change-in-production';

async function registerUser(data) {
  const { username, email, password } = data;
  const existing = await pool.query('SELECT id FROM users WHERE username = $1 OR email = $2', [username, email]);
  if (existing.rows.length > 0) throw new Error('Username or email already exists');

  const passwordHash = await bcrypt.hash(password, 10);
  const id = uuidv4();
  const result = await pool.query(
    'INSERT INTO users (id, username, email, password_hash) VALUES ($1, $2, $3, $4) RETURNING id, username, email, created_at',
    [id, username, email, passwordHash]
  );
  return result.rows[0];
}

async function loginUser(data) {
  const { username, password } = data;
  const result = await pool.query('SELECT * FROM users WHERE username = $1', [username]);
  const user = result.rows[0];
  if (!user || !(await bcrypt.compare(password, user.passwordHash || user.password_hash))) {
    throw new Error('Invalid credentials');
  }
  const token = jwt.sign({ userId: user.id, username: user.username }, JWT_SECRET, { expiresIn: '7d' });
  return { token, user: { id: user.id, username: user.username, email: user.email } };
}

module.exports = { registerUser, loginUser };