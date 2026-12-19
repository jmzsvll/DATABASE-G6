const crypto = require('crypto');
const { connect } = require('./_db');

// ---------- Accounts and sign-in ----------
// Passwords live in their own table so the six PULSE tables stay exactly as designed.
const ACCOUNT_TABLE = `CREATE TABLE IF NOT EXISTS account (
  school_email VARCHAR(100) NOT NULL,
  role VARCHAR(10) NOT NULL,
  password_hash VARCHAR(200) NOT NULL,
  PRIMARY KEY (school_email),
  CONSTRAINT chk_account_role CHECK (role IN ('student','official'))
) ENGINE=INNODB`;
// Sample students and officials (from setup.sql) sign in with this password the first time.
const DEMO_PASSWORD = 'pulse2026';
const DOMAIN = '@ustp.edu.ph';

const SECRET = crypto.createHash('sha256')
  .update(process.env.SESSION_SECRET || process.env.TIDB_PASSWORD || 'pulse-dev').digest();

function hashPassword(pw) {
  const salt = crypto.randomBytes(16).toString('hex');
  return salt + ':' + crypto.scryptSync(pw, salt, 32).toString('hex');
}
function checkPassword(pw, stored) {
  const [salt, hash] = String(stored).split(':');
  const test = crypto.scryptSync(pw, salt, 32);
  return crypto.timingSafeEqual(test, Buffer.from(hash, 'hex'));
}
function makeToken(role, id, remember) {
  const exp = Date.now() + (remember ? 30 : 1) * 24 * 3600 * 1000;
  const body = `${role}.${id}.${exp}`;
  return body + '.' + crypto.createHmac('sha256', SECRET).update(body).digest('hex');
}
function readToken(token) {
  const [role, id, exp, sig] = String(token || '').split('.');
  const body = `${role}.${id}.${exp}`;
  const good = crypto.createHmac('sha256', SECRET).update(body).digest('hex');
  if (!sig || sig.length !== good.length || !crypto.timingSafeEqual(Buffer.from(sig), Buffer.from(good)) || Date.now() > Number(exp)) {
    throw new UserError('Please sign in again.', 401);
  }
  return { role, id: Number(id) };
}

// Each official's department (the category of concerns they handle).
// Kept in its own table so the six PULSE tables stay exactly as designed.
const DEPARTMENT_TABLE = `CREATE TABLE IF NOT EXISTS official_department (
  official_id INT NOT NULL,
  category_id INT NOT NULL,
  PRIMARY KEY (official_id, category_id),
  CONSTRAINT fk_dept_official FOREIGN KEY (official_id) REFERENCES official(official_id),
  CONSTRAINT fk_dept_category FOREIGN KEY (category_id) REFERENCES category(category_id)
) ENGINE=INNODB`;

// Departments of the 10 sample officials (from setup.sql), by their position.
// Only used for an official who has no department yet.
const SAMPLE_DEPARTMENTS = {
  300001: 'Classrooms and Offices',      // Dean, CITC
  300002: 'Classrooms and Offices',      // Dean, CEA
  300003: 'Gym, Grounds and Safety',     // Director, Student Affairs
  300004: 'Classrooms and Offices',      // Head, Physical Plant and Facilities
  300005: 'Laboratories and ICT',        // Director, ICT Services
  300006: 'Library and Learning Spaces', // Head Librarian
  300007: 'Restrooms and Sanitation',    // Supervisor, Janitorial and Grounds
  300008: 'Classrooms and Offices',      // Electrician, Maintenance Unit
  300009: 'Laboratories and ICT',        // Dean, CSM
  300010: 'Gym, Grounds and Safety',     // Campus Safety and Sanitation Officer
};

// Gives every official in a department an assignment for every concern in that department.
// Safe to run again: it only adds rows that are missing.
const SYNC_ASSIGNMENTS = `
INSERT INTO assignment (concern_id, official_id, date_assigned)
SELECT c.concern_id, d.official_id, CURRENT_DATE
FROM concern c
JOIN official_department d ON d.category_id = c.category_id
WHERE NOT EXISTS (
  SELECT 1 FROM assignment a WHERE a.concern_id = c.concern_id AND a.official_id = d.official_id
)`;
const STATUSES = ['Pending', 'In Progress', 'Resolved'];

class UserError extends Error {
  constructor(message, status = 400) { super(message); this.status = status; }
}

const CONCERN_LIST = `
SELECT c.concern_id, c.description, c.status, c.date_submitted,
       cat.category_name,
       s.student_id, s.first_name AS student_first_name, s.last_name AS student_last_name, s.program,
       a.date_assigned
FROM concern c
JOIN category cat ON cat.category_id = c.category_id
JOIN student s ON s.student_id = c.student_id
LEFT JOIN (
  SELECT concern_id, MAX(date_assigned) AS date_assigned FROM assignment GROUP BY concern_id
) a ON a.concern_id = c.concern_id`;

async function canHandle(db, official_id, concern_id) {
  const [rows] = await db.query(
    'SELECT 1 FROM assignment WHERE concern_id = ? AND official_id = ? LIMIT 1', [concern_id, official_id]);
  return rows.length > 0;
}

// Creates the extra tables if needed and gives the sample officials their departments.
let prepared = false;
async function prepare(db) {
  if (prepared) return;
  await db.query(ACCOUNT_TABLE);
  await db.query(DEPARTMENT_TABLE);
  for (const [official_id, name] of Object.entries(SAMPLE_DEPARTMENTS)) {
    await db.query(
      `INSERT INTO official_department (official_id, category_id)
       SELECT o.official_id, c.category_id FROM official o, category c
       WHERE o.official_id = ? AND c.category_name = ?
         AND NOT EXISTS (SELECT 1 FROM official_department d WHERE d.official_id = o.official_id)`,
      [official_id, name]);
  }
  await db.query(SYNC_ASSIGNMENTS);
  prepared = true;
}

function need(me, role) {
  if (!me || me.role !== role) throw new UserError('Please sign in again.', 401);
  return me.id;
}

const PUBLIC = ['login', 'register', 'categories'];

const actions = {
  // Sign in with school email + password, as a student or an official.
  async login(db, { email, password, role, remember }) {
    email = String(email || '').trim().toLowerCase();
    password = String(password || '');
    if (!email || !password) throw new UserError('Enter your school email and password.');
    const table = role === 'official' ? 'official' : 'student';
    const [users] = await db.query(`SELECT * FROM ${table} WHERE LOWER(school_email) = ?`, [email]);
    const [acc] = await db.query('SELECT * FROM account WHERE school_email = ?', [email]);
    const user = users[0];
    let ok = false;
    if (user && acc.length) {
      ok = acc[0].role === table && checkPassword(password, acc[0].password_hash);
    } else if (user && password === DEMO_PASSWORD) {
      // First sign-in of a sample user: save the demo password as their account.
      await db.query('INSERT INTO account (school_email, role, password_hash) VALUES (?, ?, ?)', [email, table, hashPassword(password)]);
      ok = true;
    }
    if (!ok) throw new UserError(`Wrong email or password for ${table === "official" ? "an official" : "a student"} account.`);
    return { role: table, user, token: makeToken(table, user[table + '_id'], !!remember) };
  },

  // Create a student or official account.
  async register(db, p) {
    const role = p.role === 'official' ? 'official' : 'student';
    const email = String(p.school_email || '').trim().toLowerCase();
    const password = String(p.password || '');
    const fields = role === 'student'
      ? ['first_name', 'last_name', 'program', 'year_level']
      : ['first_name', 'last_name', 'position', 'category_id'];
    const values = fields.map((f) => String(p[f] || '').trim());
    if (values.some((x) => !x) || !email) throw new UserError('Fill in every field.');
    if (!email.endsWith(DOMAIN)) throw new UserError(`Use your ${DOMAIN} school email.`);
    if (password.length < 8) throw new UserError('Password must be at least 8 characters.');
    if (password !== String(p.confirm || '')) throw new UserError('Passwords do not match.');
    await db.beginTransaction();
    try {
      let id;
      if (role === 'student') {
        const [r] = await db.query(
          'INSERT INTO student (first_name, last_name, school_email, program, year_level) VALUES (?, ?, ?, ?, ?)',
          [values[0], values[1], email, values[2], values[3]]);
        id = r.insertId;
      } else {
        const title = String(p.title || '').trim() || null;
        const [cat] = await db.query('SELECT category_id FROM category WHERE category_id = ?', [values[3]]);
        if (!cat.length) throw new UserError('Pick your department.');
        const [r] = await db.query(
          'INSERT INTO official (title, first_name, last_name, school_email, position) VALUES (?, ?, ?, ?, ?)',
          [title, values[0], values[1], email, values[2]]);
        id = r.insertId;
        await db.query('INSERT INTO official_department (official_id, category_id) VALUES (?, ?)', [id, values[3]]);
        // Give the new official every concern already in their department.
        await db.query(SYNC_ASSIGNMENTS);
      }
      await db.query('INSERT INTO account (school_email, role, password_hash) VALUES (?, ?, ?)', [email, role, hashPassword(password)]);
      await db.commit();
      const [u] = await db.query(`SELECT * FROM ${role} WHERE ${role}_id = ?`, [id]);
      return { role, user: u[0], token: makeToken(role, id, false) };
    } catch (err) {
      await db.rollback();
      throw err;
    }
  },

  // The departments of the signed-in official.
  async myDepartments(db, _p, me) {
    const official_id = need(me, 'official');
    const [rows] = await db.query(
      `SELECT c.category_id, c.category_name FROM official_department d
       JOIN category c ON c.category_id = d.category_id WHERE d.official_id = ?`, [official_id]);
    return rows;
  },

  // An official picks a department and gets all its concerns.
  async setDepartment(db, { category_id }, me) {
    const official_id = need(me, 'official');
    const [cat] = await db.query('SELECT category_id FROM category WHERE category_id = ?', [category_id]);
    if (!cat.length) throw new UserError('Pick your department.');
    await db.query('INSERT IGNORE INTO official_department (official_id, category_id) VALUES (?, ?)', [official_id, category_id]);
    await db.query(SYNC_ASSIGNMENTS);
    return { ok: true };
  },

  async categories(db) {
    const [rows] = await db.query('SELECT * FROM category ORDER BY category_id');
    return rows;
  },

  async studentConcerns(db, _p, me) {
    const student_id = need(me, 'student');
    const [rows] = await db.query(`${CONCERN_LIST} WHERE c.student_id = ? ORDER BY c.date_submitted DESC, c.concern_id DESC`, [student_id]);
    return rows;
  },

  async officialConcerns(db, _p, me) {
    const official_id = need(me, 'official');
    const [rows] = await db.query(
      `${CONCERN_LIST}
       WHERE c.concern_id IN (SELECT concern_id FROM assignment WHERE official_id = ?)
       ORDER BY c.date_submitted DESC, c.concern_id DESC`, [official_id]);
    return rows;
  },

  // One concern with its assignments and responses (the timeline).
  async concern(db, { concern_id }, me) {
    if (!me) throw new UserError('Please sign in again.', 401);
    const [c] = await db.query(`${CONCERN_LIST} WHERE c.concern_id = ?`, [concern_id]);
    if (!c.length) throw new UserError('Concern not found.');
    if (me.role === 'student' && c[0].student_id !== me.id) throw new UserError('Concern not found.');
    const [assignments] = await db.query(
      `SELECT a.assignment_id, a.date_assigned, o.official_id, o.title, o.first_name, o.last_name, o.position
       FROM assignment a JOIN official o ON o.official_id = a.official_id
       WHERE a.concern_id = ? ORDER BY a.date_assigned, a.assignment_id`, [concern_id]);
    const [responses] = await db.query(
      `SELECT r.response_id, r.response_message, r.response_date, o.title, o.first_name, o.last_name
       FROM response r JOIN assignment a ON a.assignment_id = r.assignment_id
       JOIN official o ON o.official_id = a.official_id
       WHERE a.concern_id = ? ORDER BY r.response_date, r.response_id`, [concern_id]);
    if (me.role === 'official' && !(await canHandle(db, me.id, concern_id))) throw new UserError('Concern not found.');
    return { ...c[0], assignments, responses };
  },

  // Student submits a concern. It is assigned to every official in that department.
  async submit(db, { category_id, description }, me) {
    const student_id = need(me, 'student');
    description = String(description || '').trim();
    if (!description) throw new UserError('Describe the problem first.');
    if (description.length > 2000) throw new UserError('Description is too long (2000 characters max).');
    await db.beginTransaction();
    try {
      const [r] = await db.query(
        'INSERT INTO concern (student_id, category_id, description) VALUES (?, ?, ?)',
        [student_id, category_id, description]);
      await db.query(
        `INSERT INTO assignment (concern_id, official_id, date_assigned)
         SELECT ?, official_id, CURRENT_DATE FROM official_department WHERE category_id = ?`,
        [r.insertId, category_id]);
      await db.commit();
      return { concern_id: r.insertId };
    } catch (err) {
      await db.rollback();
      throw err;
    }
  },

  // Official responds to a concern assigned to them and sets its status.
  async respond(db, { concern_id, message, status }, me) {
    const official_id = need(me, 'official');
    message = String(message || '').trim();
    if (!STATUSES.includes(status)) throw new UserError('Pick a valid status.');
    if (!(await canHandle(db, official_id, concern_id))) throw new UserError('This concern is not assigned to you.');
    if (status === 'Resolved' && !message) {
      const [prev] = await db.query(
        `SELECT 1 FROM response r JOIN assignment a ON a.assignment_id = r.assignment_id
         WHERE a.concern_id = ? LIMIT 1`, [concern_id]);
      if (!prev.length) throw new UserError('Write a response before marking the concern Resolved.');
    }
    await db.beginTransaction();
    try {
      const [a] = await db.query(
        'SELECT assignment_id FROM assignment WHERE concern_id = ? AND official_id = ? ORDER BY assignment_id DESC LIMIT 1',
        [concern_id, official_id]);
      if (message) {
        if (message.length > 2000) throw new UserError('Response is too long (2000 characters max).');
        await db.query(
          'INSERT INTO response (assignment_id, response_message, response_date) VALUES (?, ?, CURRENT_DATE)',
          [a[0].assignment_id, message]);
      }
      await db.query('UPDATE concern SET status = ? WHERE concern_id = ?', [status, concern_id]);
      await db.commit();
      return { ok: true };
    } catch (err) {
      await db.rollback();
      throw err;
    }
  },
};

module.exports = async (req, res) => {
  if (req.method !== 'POST') return res.status(405).json({ error: 'Use POST' });
  const { action, token, ...params } = req.body || {};
  const fn = actions[action];
  if (!fn) return res.status(400).json({ error: 'Unknown action' });
  let db;
  try {
    const me = PUBLIC.includes(action) ? null : readToken(token);
    db = await connect();
    await prepare(db);
    res.json(await fn(db, params, me));
  } catch (err) {
    let msg = err.message;
    if (err.code === 'ER_DUP_ENTRY') msg = 'That school email is already registered.';
    const status = err instanceof UserError ? err.status : err.code === 'ER_DUP_ENTRY' ? 400 : 500;
    res.status(status).json({ error: msg });
  } finally {
    if (db) await db.end();
  }
};
