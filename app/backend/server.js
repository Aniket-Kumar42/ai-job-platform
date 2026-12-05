// Stand-in backend. Replace with your real Node/Express backend.
// Requirements for the DevOps setup to work with YOUR backend:
//   1. listen on process.env.PORT (5000)
//   2. read the database URL from process.env.MONGO_URL
//   3. expose GET /health (200 = healthy, 503 = unhealthy) for Nagios
const express = require('express');
const os = require('os');
const { MongoClient } = require('mongodb');

const app = express();
app.use(express.json());

const PORT = process.env.PORT || 5000;
const MONGO_URL = process.env.MONGO_URL || 'mongodb://localhost:27017/aijp';

let db = null;

async function connectMongo() {
  for (;;) {
    try {
      const client = new MongoClient(MONGO_URL, { serverSelectionTimeoutMS: 2000 });
      await client.connect();
      db = client.db();
      console.log('MongoDB connected');
      return;
    } catch (err) {
      console.log('MongoDB not ready, retrying in 3s...');
      await new Promise((r) => setTimeout(r, 3000));
    }
  }
}

const SKILLS = [
  'javascript', 'react', 'node', 'express', 'mongodb', 'python', 'java', 'sql',
  'docker', 'terraform', 'puppet', 'nagios', 'git', 'linux', 'aws', 'html', 'css',
  'machine learning', 'communication', 'teamwork'
];

function findSkills(text) {
  const t = (text || '').toLowerCase();
  return SKILLS.filter((s) => t.includes(s));
}

// Health check used by Nagios. 503 when the database is unreachable.
app.get('/health', async (req, res) => {
  try {
    if (!db) throw new Error('db not connected');
    await db.command({ ping: 1 });
    res.status(200).json({ status: 'ok', host: os.hostname(), db: 'up' });
  } catch (err) {
    res.status(503).json({ status: 'unhealthy', host: os.hostname(), db: 'down' });
  }
});

// Shows which backend container answered (useful to see load balancing)
app.get('/api/info', (req, res) => {
  res.json({ backend: os.hostname(), uptimeSeconds: Math.round(process.uptime()) });
});

// Very simple stand-in for the AI resume analysis / skill gap logic
app.post('/api/analyze', async (req, res) => {
  const { resumeText = '', jobText = '' } = req.body || {};
  const have = findSkills(resumeText);
  const need = findSkills(jobText);
  const matched = need.filter((s) => have.includes(s));
  const missing = need.filter((s) => !have.includes(s));
  const score = need.length ? Math.round((matched.length / need.length) * 100) : 0;
  const result = { score, matched, missing, backend: os.hostname() };
  try {
    if (db) await db.collection('analyses').insertOne({ ...result, createdAt: new Date() });
  } catch (err) {
    console.log('Could not save analysis:', err.message);
  }
  res.json(result);
});

app.get('/api/stats', async (req, res) => {
  try {
    const count = db ? await db.collection('analyses').countDocuments() : 0;
    res.json({ analyses: count, backend: os.hostname() });
  } catch (err) {
    res.status(503).json({ error: 'db unavailable' });
  }
});

connectMongo();
app.listen(PORT, () => console.log(`Backend listening on ${PORT} (${os.hostname()})`));
