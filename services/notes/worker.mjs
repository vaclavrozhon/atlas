import { selectionManifest } from './selection-manifest.mjs';

const initialized = new WeakMap();
const uuid = /^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$/i;
const tokenPattern = /^[0-9a-f]{64}$/;
const problemPattern = /^(TCS-\d{4,}|GH-\d+|P-[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12})$/;
const publicColumns = 'seq, id, problem_id, author, text, created_at';
const proposalFields = ['title', 'category', 'statement', 'sources', 'author'];
const proposalColumns = 'seq, id, title, category, statement, sources, author, created_at';

const selectionSchema = `(
  problem_id TEXT PRIMARY KEY,
  color TEXT NOT NULL CHECK(color IN ('green', 'yellow', 'red')),
  area TEXT NOT NULL,
  revision INTEGER NOT NULL CHECK(revision >= 1),
  updated_at TEXT NOT NULL
)`;

async function upgradeSelectionColors(db) {
  const table = await db.prepare("SELECT sql FROM sqlite_master WHERE type = 'table' AND name = 'selection_choices'").first();
  if (table.sql.includes("'yellow'")) return;
  // SQLite needs a table rebuild to widen a CHECK constraint. Copy and rename
  // in one transaction so every reader and writer continues using the same table.
  await db.batch([
    db.prepare(`CREATE TABLE selection_choices_upgrade ${selectionSchema}`),
    db.prepare(`INSERT INTO selection_choices_upgrade(problem_id, color, area, revision, updated_at)
      SELECT problem_id, color, area, revision, updated_at FROM selection_choices`),
    db.prepare('DROP TABLE selection_choices'),
    db.prepare('ALTER TABLE selection_choices_upgrade RENAME TO selection_choices'),
  ]);
}

async function initialize(db) {
  if (!initialized.has(db)) {
    const pending = db.batch([
      // New public comments never import legacy notes or the editorial archive.
      ...['notes', 'public_comments'].flatMap(table => [
        db.prepare(`CREATE TABLE IF NOT EXISTS ${table} (
        seq INTEGER PRIMARY KEY AUTOINCREMENT,
        id TEXT NOT NULL UNIQUE,
        problem_id TEXT NOT NULL,
        author TEXT NOT NULL,
        text TEXT NOT NULL,
        created_at TEXT NOT NULL,
        owner_hash TEXT NOT NULL,
        deleted INTEGER NOT NULL DEFAULT 0
      )`),
        db.prepare(`CREATE INDEX IF NOT EXISTS ${table}_problem ON ${table}(problem_id, seq)`),
      ]),
      db.prepare(`CREATE TABLE IF NOT EXISTS note_limits (
        fingerprint TEXT PRIMARY KEY, window INTEGER NOT NULL, count INTEGER NOT NULL
      )`),
      db.prepare(`CREATE TABLE IF NOT EXISTS votes (
        problem_id TEXT NOT NULL, voter_hash TEXT NOT NULL,
        value INTEGER NOT NULL CHECK(value IN (-1, 0, 1)),
        revision INTEGER NOT NULL,
        PRIMARY KEY(problem_id, voter_hash)
      )`),
      db.prepare('CREATE INDEX IF NOT EXISTS votes_voter ON votes(voter_hash)'),
      db.prepare(`CREATE TABLE IF NOT EXISTS proposals (
        seq INTEGER PRIMARY KEY AUTOINCREMENT, id TEXT NOT NULL UNIQUE,
        title TEXT NOT NULL, category TEXT NOT NULL, statement TEXT NOT NULL,
        sources TEXT NOT NULL, author TEXT NOT NULL, created_at TEXT NOT NULL,
        owner_hash TEXT NOT NULL, deleted INTEGER NOT NULL DEFAULT 0
      )`),
      db.prepare(`CREATE TABLE IF NOT EXISTS selection_choices ${selectionSchema}`),
    ]).then(() => upgradeSelectionColors(db)).catch(error => { initialized.delete(db); throw error; });
    initialized.set(db, pending);
  }
  return initialized.get(db);
}

async function digest(value) {
  const bytes = await crypto.subtle.digest('SHA-256', new TextEncoder().encode(value));
  return [...new Uint8Array(bytes)].map(byte => byte.toString(16).padStart(2, '0')).join('');
}

function equal(a, b) {
  if (typeof a !== 'string' || typeof b !== 'string' || a.length !== b.length) return false;
  let difference = 0;
  for (let i = 0; i < a.length; i++) difference |= a.charCodeAt(i) ^ b.charCodeAt(i);
  return difference === 0;
}

function publicNote(row) {
  return Object.fromEntries(['seq', 'id', 'problem_id', 'author', 'text', 'created_at'].map(key => [key, row[key]]));
}

const voteTotals = `SELECT problem_id, SUM(value = 1) AS up, SUM(value = -1) AS down,
  SUM(value) AS score FROM votes`;
async function voteState(db, problemId, voterHash) {
  const row = await db.prepare('SELECT value, revision FROM votes WHERE problem_id = ? AND voter_hash = ?').bind(problemId, voterHash).first();
  const totals = await db.prepare(voteTotals+' WHERE problem_id = ? GROUP BY problem_id').bind(problemId).first();
  return {vote: {problem_id: problemId, value: row?.value || 0, revision: row?.revision || 0},
    totals: totals || {problem_id: problemId, up: 0, down: 0, score: 0}};
}

async function selectionState(db, problemId) {
  const saved = await db.prepare('SELECT problem_id, color, area, revision, updated_at FROM selection_choices WHERE problem_id = ?').bind(problemId).first();
  if (saved) return saved;
  const initial = selectionManifest.cards[problemId];
  return {problem_id: problemId, color: initial.color, area: initial.area, revision: 0, updated_at: null};
}

async function bodyJSON(request) {
  if (!request.headers.get('content-type')?.toLowerCase().startsWith('application/json')) {
    throw Object.assign(new Error('Use a JSON request.'), {status: 415});
  }
  if (!request.body) throw Object.assign(new Error('Enter your contribution.'), {status: 400});
  const reader = request.body.getReader(), chunks = [];
  let length = 0;
  while (true) {
    const {done, value} = await reader.read();
    if (done) break;
    length += value.byteLength;
    if (length > 350000) {
      await reader.cancel();
      throw Object.assign(new Error('This contribution is too long.'), {status: 413});
    }
    chunks.push(value);
  }
  const bytes = new Uint8Array(length);
  let offset = 0;
  for (const chunk of chunks) { bytes.set(chunk, offset); offset += chunk.length; }
  try { return JSON.parse(new TextDecoder().decode(bytes)); }
  catch { throw Object.assign(new Error('Invalid contribution data.'), {status: 400}); }
}

function publicProposal(row) {
  return Object.fromEntries(['seq', 'id', ...proposalFields, 'created_at'].map(key => [key, row[key]]));
}

async function postLimit(request, env) {
  const window = Math.floor(Date.now() / 600000);
  const fingerprint = await digest(env.NOTES_ADMIN_TOKEN + '\n' + (request.headers.get('cf-connecting-ip') || 'unknown'));
  const limit = await env.DB.prepare(`INSERT INTO note_limits(fingerprint, window, count) VALUES (?, ?, 1)
    ON CONFLICT(fingerprint) DO UPDATE SET window = excluded.window,
    count = CASE WHEN note_limits.window = excluded.window THEN note_limits.count + 1 ELSE 1 END
    RETURNING count`).bind(fingerprint, window).first();
  await env.DB.prepare('DELETE FROM note_limits WHERE window < ?').bind(window - 1).run();
  return limit.count > 5;
}

export default {
  async fetch(request, env) {
    const url = new URL(request.url), origin = request.headers.get('origin');
    // Table names come only from this fixed allowlist, never from request data.
    const noteTable = /^\/api\/comments(?:\/|$)/i.test(url.pathname) ? 'public_comments' : 'notes';
    const noteCollection = url.pathname === '/api/notes' || url.pathname === '/api/comments';
    const allowed = new Set(['https://vaclavrozhon.github.io', url.origin]);
    // Development origins must be supplied explicitly in the local test server.
    for (const item of (env.NOTES_ALLOWED_ORIGINS || '').split(',')) if (item.trim()) allowed.add(item.trim());
    const headers = {'Content-Type': 'application/json; charset=utf-8', 'Cache-Control': 'no-store', 'X-Content-Type-Options': 'nosniff', 'Vary': 'Origin'};
    if (origin && allowed.has(origin)) headers['Access-Control-Allow-Origin'] = origin;
    const reply = (value, status = 200, extra = {}) => new Response(JSON.stringify(value), {status, headers: {...headers, ...extra}});
    if (origin && !allowed.has(origin)) return reply({error: 'This origin is not allowed.'}, 403);
    if (request.method === 'OPTIONS') return new Response(null, {status: 204, headers: {...headers,
      'Access-Control-Allow-Methods': 'GET, POST, DELETE, OPTIONS',
      'Access-Control-Allow-Headers': 'Content-Type, Authorization', 'Access-Control-Max-Age': '600'}});
    try {
      if (!env.DB) return reply({error: 'Notes are temporarily unavailable.'}, 503);
      await initialize(env.DB);
      if (url.pathname === '/health' && request.method === 'GET') {
        await env.DB.prepare('SELECT seq FROM notes LIMIT 1').first();
        return reply({ok: true});
      }
      if (url.pathname === '/' && request.method === 'GET') return reply({service: 'TCS500 benchmark public notes', website: 'https://vaclavrozhon.github.io/atlas/'});
      if (url.pathname === '/api/selection/auth' && request.method === 'POST') {
        // Compatibility with older readers; selection editing is now public.
        return reply({can_edit: true, version: selectionManifest.version});
      }
      if (url.pathname === '/api/selection' && request.method === 'GET') {
        const result = await env.DB.prepare('SELECT problem_id, color, area, revision, updated_at FROM selection_choices ORDER BY problem_id').all();
        // Retiring a catalogue card does not delete its shared choice. It simply
        // stops exposing the row until that same stable ID is active again.
        return reply({version: selectionManifest.version, selection_format: 2,
          choices: result.results.filter(row => Object.hasOwn(selectionManifest.cards, row.problem_id))});
      }
      if (url.pathname === '/api/selection' && request.method === 'POST') {
        const input = await bodyJSON(request);
        if (!input || typeof input !== 'object' || Array.isArray(input) ||
            typeof input.problem_id !== 'string' || !Object.hasOwn(selectionManifest.cards, input.problem_id) ||
            !['green', 'yellow', 'red'].includes(input.color) || !Number.isSafeInteger(input.revision) || input.revision < 1)
          return reply({error: 'Invalid selection change.'}, 400);
        const previous = input.previous;
        if (previous !== undefined && (!previous || typeof previous !== 'object' || Array.isArray(previous) ||
            !['green', 'yellow', 'red'].includes(previous.color) || typeof previous.area !== 'string'))
          return reply({error: 'Invalid previous selection.'}, 400);
        const initial = selectionManifest.cards[input.problem_id];
        if (!initial.area_options.includes(input.area)) return reply({error: 'This card cannot be moved to that category.'}, 400);
        const current = await selectionState(env.DB, input.problem_id);
        const matches = row => row.revision === input.revision && row.color === input.color && row.area === input.area;
        if (matches(current)) return reply({choice: current, version: selectionManifest.version});
        // An unrelated publication must not block edits. Check this card's
        // revision and the state the reader actually displayed instead.
        // The latter also detects a changed default before any manual edit.
        if (input.revision !== current.revision + 1 ||
            (previous && (previous.color !== current.color || previous.area !== current.area)))
          return reply({error: 'Someone else changed this card. Review the current choice and try again.', choice: current, version: selectionManifest.version}, 409);
        await env.DB.prepare(`INSERT INTO selection_choices(problem_id, color, area, revision, updated_at) VALUES (?, ?, ?, ?, ?)
          ON CONFLICT(problem_id) DO UPDATE SET color = excluded.color, area = excluded.area,
          revision = excluded.revision, updated_at = excluded.updated_at
          WHERE selection_choices.revision = excluded.revision - 1`)
          .bind(input.problem_id, input.color, input.area, input.revision, new Date().toISOString()).run();
        const saved = await selectionState(env.DB, input.problem_id);
        if (!matches(saved)) return reply({error: 'Someone else changed this card. Review the current choice and try again.', choice: saved, version: selectionManifest.version}, 409);
        return reply({choice: saved, version: selectionManifest.version});
      }
      if (url.pathname === '/api/proposals' && request.method === 'GET') {
        const raw = url.searchParams.get('before'), before = raw === null ? Number.MAX_SAFE_INTEGER : Number(raw);
        if (!Number.isSafeInteger(before) || before < 1) return reply({error: 'Invalid page cursor.'}, 400);
        const result = await env.DB.prepare(`SELECT ${proposalColumns} FROM proposals WHERE deleted = 0 AND seq < ? ORDER BY seq DESC LIMIT 201`).bind(before).all();
        const proposals = result.results.slice(0, 200);
        return reply({proposals, next: result.results.length > 200 ? proposals.at(-1).seq : null});
      }
      if (url.pathname === '/api/proposals' && request.method === 'POST') {
        if (!tokenPattern.test(env.NOTES_ADMIN_TOKEN || '')) return reply({error: 'Suggestions are temporarily unavailable.'}, 503);
        const input = await bodyJSON(request);
        if (!input || typeof input !== 'object' || Array.isArray(input)) return reply({error: 'Invalid suggestion data.'}, 400);
        if (input.website) return reply({error: 'The submission could not be accepted.'}, 400);
        if (!uuid.test(input.id || '') || !tokenPattern.test(input.edit_token || '')) return reply({error: 'Invalid suggestion identifier.'}, 400);
        for (const [field, max] of [['title', 200], ['statement', 50000]]) {
          if (typeof input[field] !== 'string' || !input[field].trim() || input[field].length > max) return reply({error: `Enter a ${field} of at most ${max.toLocaleString('en')} characters.`}, 400);
        }
        for (const [field, max] of [['category', 80], ['sources', 5000], ['author', 80]]) {
          if (input[field] !== undefined && (typeof input[field] !== 'string' || input[field].length > max)) return reply({error: `Use at most ${max.toLocaleString('en')} characters for ${field}.`}, 400);
        }
        if (input.category && !/^[a-z0-9-]+$/.test(input.category)) return reply({error: 'Choose a category or leave it undecided.'}, 400);
        const values = Object.fromEntries(proposalFields.map(field => [field, input[field]?.trim() || (field === 'author' ? 'Anonymous' : '')]));
        const id = 'P-' + input.id.toLowerCase(), ownerHash = await digest(input.edit_token);
        const matches = row => equal(ownerHash, row.owner_hash) && proposalFields.every(field => row[field] === values[field]);
        const existing = await env.DB.prepare('SELECT * FROM proposals WHERE id = ?').bind(id).first();
        if (existing) {
          if (existing.deleted) return reply({error: 'This suggestion has been removed.'}, 410);
          if (!matches(existing)) return reply({error: 'This submission identifier has already been used.'}, 409);
          return reply({proposal: publicProposal(existing)});
        }
        if (await postLimit(request, env)) return reply({error: 'Please wait a few minutes before posting again.'}, 429, {'Retry-After': String(600 - Math.floor(Date.now() / 1000) % 600)});
        await env.DB.prepare(`INSERT INTO proposals(id, title, category, statement, sources, author, created_at, owner_hash)
          VALUES (?, ?, ?, ?, ?, ?, ?, ?) ON CONFLICT(id) DO NOTHING`)
          .bind(id, ...proposalFields.map(field => values[field]), new Date().toISOString(), ownerHash).run();
        const row = await env.DB.prepare('SELECT * FROM proposals WHERE id = ?').bind(id).first();
        if (row.deleted || !matches(row)) return reply({error: 'This submission identifier has already been used.'}, 409);
        return reply({proposal: publicProposal(row)}, 201);
      }
      const proposalMatch = url.pathname.match(/^\/api\/proposals\/(P-[0-9a-f-]+)$/);
      if (proposalMatch && request.method === 'DELETE') {
        const id = proposalMatch[1];
        if (!uuid.test(id.slice(2))) return reply({error: 'Invalid suggestion identifier.'}, 400);
        const token = request.headers.get('authorization')?.replace(/^Bearer /, '') || '';
        if (!tokenPattern.test(token)) return reply({error: 'You cannot remove this suggestion.'}, 403);
        const row = await env.DB.prepare('SELECT owner_hash FROM proposals WHERE id = ?').bind(id).first();
        if (!row) return reply({error: 'Suggestion not found.'}, 404);
        const admin = tokenPattern.test(env.NOTES_ADMIN_TOKEN || '') && equal(token, env.NOTES_ADMIN_TOKEN);
        if (!admin && !equal(await digest(token), row.owner_hash)) return reply({error: 'You cannot remove this suggestion.'}, 403);
        await env.DB.prepare("UPDATE proposals SET deleted = 1, title = '', category = '', statement = '', sources = '', author = '' WHERE id = ?").bind(id).run();
        return reply({removed: true});
      }
      if (url.pathname === '/api/votes' && ['GET', 'POST'].includes(request.method)) {
        const authorization = request.headers.get('authorization');
        const token = authorization?.replace(/^Bearer /, '') || '';
        if ((authorization || request.method === 'POST') && !tokenPattern.test(token)) return reply({error: 'Invalid voter identity.'}, 400);
        const voterHash = token ? await digest(token) : null;
        if (request.method === 'GET') {
          const totals = await env.DB.prepare(voteTotals+' GROUP BY problem_id').all();
          const own = voterHash ? await env.DB.prepare('SELECT problem_id, value, revision FROM votes WHERE voter_hash = ?').bind(voterHash).all() : {results: []};
          return reply({votes: totals.results, mine: own.results});
        }
        const input = await bodyJSON(request);
        if (!input || typeof input !== 'object' || Array.isArray(input) ||
            !problemPattern.test(input.problem_id || '') || ![-1, 0, 1].includes(input.value) ||
            !Number.isSafeInteger(input.revision) || input.revision < 1) return reply({error: 'Invalid vote.'}, 400);
        const current = await voteState(env.DB, input.problem_id, voterHash);
        // Repeating a request sets the same vote; it never adds another one.
        if (current.vote.revision === input.revision && current.vote.value === input.value) return reply(current);
        if (input.revision !== current.vote.revision + 1) return reply({error: 'Your vote changed in another tab. Please try again.', ...current}, 409);
        await env.DB.prepare(`INSERT INTO votes(problem_id, voter_hash, value, revision) VALUES (?, ?, ?, ?)
          ON CONFLICT(problem_id, voter_hash) DO UPDATE SET value = excluded.value, revision = excluded.revision
          WHERE votes.revision = excluded.revision - 1`).bind(input.problem_id, voterHash, input.value, input.revision).run();
        const saved = await voteState(env.DB, input.problem_id, voterHash);
        if (saved.vote.revision !== input.revision || saved.vote.value !== input.value) return reply({error: 'Your vote changed in another tab. Please try again.', ...saved}, 409);
        return reply(saved);
      }
      if (noteCollection && request.method === 'GET') {
        const raw = url.searchParams.get('before');
        const before = raw === null ? Number.MAX_SAFE_INTEGER : Number(raw);
        if (!Number.isSafeInteger(before) || before < 1) return reply({error: 'Invalid page cursor.'}, 400);
        const result = await env.DB.prepare(`SELECT ${publicColumns} FROM ${noteTable} WHERE deleted = 0 AND seq < ? ORDER BY seq DESC LIMIT 201`).bind(before).all();
        const notes = result.results.slice(0, 200);
        return reply({notes, next: result.results.length > 200 ? notes.at(-1).seq : null});
      }
      if (noteCollection && request.method === 'POST') {
        if (!tokenPattern.test(env.NOTES_ADMIN_TOKEN || '')) return reply({error: 'Notes are temporarily unavailable.'}, 503);
        const input = await bodyJSON(request);
        if (!input || typeof input !== 'object' || Array.isArray(input)) return reply({error: 'Invalid note data.'}, 400);
        if (input.website) return reply({error: 'The submission could not be accepted.'}, 400);
        if (!uuid.test(input.id || '') || !tokenPattern.test(input.edit_token || '') || !problemPattern.test(input.problem_id || '')) return reply({error: 'Invalid note identifier.'}, 400);
        if (typeof input.text !== 'string' || !input.text.trim() || input.text.length > 20000) return reply({error: 'Enter a note of at most 20,000 characters.'}, 400);
        if (input.author !== undefined && (typeof input.author !== 'string' || input.author.length > 80)) return reply({error: 'Use a name of at most 80 characters.'}, 400);
        const text = input.text.trim(), author = input.author?.trim() || 'Anonymous', ownerHash = await digest(input.edit_token);
        const existing = await env.DB.prepare(`SELECT * FROM ${noteTable} WHERE id = ?`).bind(input.id).first();
        if (existing) {
          if (existing.deleted) return reply({error: 'This note has been removed.'}, 410);
          if (!equal(ownerHash, existing.owner_hash) || existing.text !== text || existing.author !== author || existing.problem_id !== input.problem_id) return reply({error: 'This submission identifier has already been used.'}, 409);
          return reply({note: publicNote(existing)}, 200);
        }
        const window = Math.floor(Date.now() / 600000);
        const fingerprint = await digest(env.NOTES_ADMIN_TOKEN + '\n' + (request.headers.get('cf-connecting-ip') || 'unknown'));
        const limit = await env.DB.prepare(`INSERT INTO note_limits(fingerprint, window, count) VALUES (?, ?, 1)
          ON CONFLICT(fingerprint) DO UPDATE SET window = excluded.window,
          count = CASE WHEN note_limits.window = excluded.window THEN note_limits.count + 1 ELSE 1 END
          RETURNING count`).bind(fingerprint, window).first();
        if (limit.count > 5) return reply({error: 'Please wait a few minutes before posting another note.'}, 429, {'Retry-After': String(600 - Math.floor(Date.now() / 1000) % 600)});
        const created = new Date().toISOString();
        await env.DB.batch([
          env.DB.prepare('DELETE FROM note_limits WHERE window < ?').bind(window - 1),
          env.DB.prepare(`INSERT INTO ${noteTable}(id, problem_id, author, text, created_at, owner_hash) VALUES (?, ?, ?, ?, ?, ?) ON CONFLICT(id) DO NOTHING`)
            .bind(input.id, input.problem_id, author, text, created, ownerHash),
        ]);
        const note = await env.DB.prepare(`SELECT * FROM ${noteTable} WHERE id = ?`).bind(input.id).first();
        // Concurrent retries must not turn a conflicting request into success.
        if (note.deleted || !equal(note.owner_hash, ownerHash) || note.text !== text || note.author !== author || note.problem_id !== input.problem_id) return reply({error: 'This submission identifier has already been used.'}, 409);
        return reply({note: publicNote(note)}, 201);
      }
      const match = url.pathname.match(/^\/api\/(?:notes|comments)\/([0-9a-f-]+)$/i);
      if (match && request.method === 'DELETE') {
        if (!uuid.test(match[1])) return reply({error: 'Invalid note identifier.'}, 400);
        const token = request.headers.get('authorization')?.replace(/^Bearer /, '') || '';
        if (!tokenPattern.test(token)) return reply({error: 'You cannot remove this note.'}, 403);
        const row = await env.DB.prepare(`SELECT owner_hash FROM ${noteTable} WHERE id = ?`).bind(match[1]).first();
        if (!row) return reply({error: 'Note not found.'}, 404);
        const admin = tokenPattern.test(env.NOTES_ADMIN_TOKEN || '') && equal(token, env.NOTES_ADMIN_TOKEN);
        if (!admin && !equal(await digest(token), row.owner_hash)) return reply({error: 'You cannot remove this note.'}, 403);
        await env.DB.prepare(`UPDATE ${noteTable} SET deleted = 1, text = '', author = '' WHERE id = ?`).bind(match[1]).run();
        return reply({removed: true});
      }
      return reply({error: 'Not found.'}, 404);
    } catch (error) {
      if (error.status) return reply({error: error.message}, error.status);
      // Do not expose database statements, input, or credentials in public errors.
      return reply({error: url.pathname === '/api/votes' ? 'Voting is temporarily unavailable. Please retry.' : 'Notes are temporarily unavailable. Your draft has not been discarded.'}, 503);
    }
  },
};
