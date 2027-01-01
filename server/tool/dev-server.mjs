import http from 'node:http';
import { handleRequest } from '../api/_core.js';

const port = Number(process.argv[2] || process.env.PORT || 5301);

const CORS = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Methods': 'GET,POST,OPTIONS',
  'Access-Control-Allow-Headers': 'Content-Type',
};

async function readBody(req) {
  const chunks = [];
  let size = 0;
  for await (const chunk of req) {
    size += chunk.length;
    if (size > 220 * 1024) throw new Error('too_large');
    chunks.push(chunk);
  }
  if (chunks.length === 0) return null;
  return JSON.parse(Buffer.concat(chunks).toString('utf8'));
}

const server = http.createServer(async (req, res) => {
  for (const [key, value] of Object.entries(CORS)) res.setHeader(key, value);
  const url = new URL(req.url, `http://${req.headers.host || 'localhost'}`);

  try {
    const body = req.method === 'POST' ? await readBody(req) : null;
    const result = await handleRequest({
      method: req.method,
      code: url.searchParams.get('code') ?? '',
      body,
    });

    res.statusCode = result.status;
    if (result.status === 204) return res.end();
    res.setHeader('Content-Type', 'application/json; charset=utf-8');
    res.setHeader('Cache-Control', 'no-store');
    res.end(JSON.stringify(result.body));
  } catch (error) {
    res.statusCode = 400;
    res.setHeader('Content-Type', 'application/json; charset=utf-8');
    res.end(JSON.stringify({ ok: false, error: 'bad_request', detail: String(error) }));
  }
});

server.listen(port, '0.0.0.0', () => {
  console.log(`安排本同步服务已启动：http://127.0.0.1:${port}`);
  console.log(`Android 模拟器请使用：http://10.0.2.2:${port}`);
});
