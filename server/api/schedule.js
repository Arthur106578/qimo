import { handleRequest } from './_core.js';

const CORS = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Methods': 'GET,POST,OPTIONS',
  'Access-Control-Allow-Headers': 'Content-Type',
};

export default async function handler(req, res) {
  const url = new URL(req.url, 'http://localhost');
  const result = await handleRequest({
    method: req.method,
    code: url.searchParams.get('code') ?? '',
    body: req.body,
  });

  res.statusCode = result.status;
  for (const [key, value] of Object.entries(CORS)) res.setHeader(key, value);
  if (result.status === 204) return res.end();
  res.setHeader('Content-Type', 'application/json; charset=utf-8');
  res.setHeader('Cache-Control', 'no-store');
  res.end(JSON.stringify(result.body));
}
