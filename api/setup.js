const fs = require('fs');
const path = require('path');
const { connect } = require('./_db');

// Creates the six PULSE tables and loads the sample data (safe to run again).
module.exports = async (req, res) => {
  if (req.method !== 'POST') return res.status(405).json({ error: 'Use POST' });
  let db;
  try {
    const sql = fs.readFileSync(path.join(process.cwd(), 'setup.sql'), 'utf8');
    db = await connect({ multipleStatements: true });
    await db.query(sql);
    res.json({ ok: true });
  } catch (err) {
    res.status(500).json({ error: err.message });
  } finally {
    if (db) await db.end();
  }
};
