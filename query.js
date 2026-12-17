const { connect } = require('./_db');

const ALLOWED = /^(select|with|show|describe|desc|explain)\b/i;

// Runs one read-only query and returns the rows.
module.exports = async (req, res) => {
  const sql = String((req.body && req.body.sql) || req.query.sql || '')
    .trim()
    .replace(/;\s*$/, '');
  if (!sql) return res.status(400).json({ error: 'Type a query first.' });
  if (!ALLOWED.test(sql) || sql.includes(';')) {
    return res.status(400).json({
      error: 'Only one SELECT, SHOW or DESCRIBE query at a time is allowed on the live site.',
    });
  }
  let db;
  try {
    db = await connect();
    await db.beginTransaction();
    const [rows, fields] = await db.query(sql);
    await db.rollback();
    res.json({ columns: (fields || []).map((f) => f.name), rows });
  } catch (err) {
    res.status(400).json({ error: err.message });
  } finally {
    if (db) await db.end();
  }
};
