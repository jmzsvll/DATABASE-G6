const mysql = require('mysql2/promise');

// Connection details come from the TiDB Cloud integration on Vercel.
function connect(options = {}) {
  return mysql.createConnection({
    host: process.env.TIDB_HOST,
    port: Number(process.env.TIDB_PORT || 4000),
    user: process.env.TIDB_USER,
    password: process.env.TIDB_PASSWORD,
    database: process.env.TIDB_DATABASE,
    ssl: process.env.TIDB_HOST && !['localhost', '127.0.0.1'].includes(process.env.TIDB_HOST)
      ? { minVersion: 'TLSv1.2', rejectUnauthorized: true }
      : undefined,
    dateStrings: true,
    ...options,
  });
}

module.exports = { connect };
