import { readSchedule, writeSchedule } from './_store.js';

const CODE_RE = /^[A-Z2-9]{6,12}$/;
const MAX_BODY = 200 * 1024;
const ALPHABET = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';

function randomCode(length = 8) {
  let out = '';
  for (let i = 0; i < length; i += 1) {
    out += ALPHABET[Math.floor(Math.random() * ALPHABET.length)];
  }
  return out;
}

function fail(status, message) {
  return { status, body: { ok: false, error: message } };
}

/**
 * 同步接口的纯逻辑：Vercel Function 与本地 dev-server 共用。
 * 请求：{ method, code, body }
 * 返回：{ status, body }
 */
export async function handleRequest({ method, code = '', body = null }) {
  const normalized = String(code).trim().toUpperCase();

  if (method === 'OPTIONS') return { status: 204, body: null };

  if (method === 'GET') {
    if (!CODE_RE.test(normalized)) return fail(400, 'bad_code');
    const record = await readSchedule(normalized);
    if (!record) return fail(404, 'not_found');
    return {
      status: 200,
      body: {
        ok: true,
        code: record.code,
        updatedAt: record.updatedAt,
        data: record.data,
      },
    };
  }

  if (method === 'POST') {
    if (!body || typeof body !== 'object' || Array.isArray(body)) {
      return fail(400, 'bad_body');
    }
    if (!body.data || typeof body.data !== 'object' || Array.isArray(body.data)) {
      return fail(400, 'bad_data');
    }
    const encoded = JSON.stringify(body);
    if (Buffer.byteLength(encoded, 'utf8') > MAX_BODY) return fail(413, 'too_large');

    const target = normalized || randomCode();
    if (!CODE_RE.test(target)) return fail(400, 'bad_code');

    const record = await writeSchedule(target, { data: body.data });
    return {
      status: 200,
      body: { ok: true, code: record.code, updatedAt: record.updatedAt },
    };
  }

  return fail(405, 'method_not_allowed');
}
