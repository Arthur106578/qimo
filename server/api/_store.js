import { promises as fs } from 'node:fs';
import path from 'node:path';

const token = process.env.BLOB_READ_WRITE_TOKEN;
const dataDir = path.join(process.cwd(), '.data');
const dataFile = path.join(dataDir, 'schedules.json');

let blobModule;

/** 只有配置了 Vercel Blob token 时才加载依赖，本地开发无需 npm install。 */
async function blob() {
  if (!blobModule) blobModule = await import('@vercel/blob');
  return blobModule;
}

async function readLocalAll() {
  try {
    return JSON.parse(await fs.readFile(dataFile, 'utf8'));
  } catch {
    return {};
  }
}

async function writeLocalAll(all) {
  await fs.mkdir(dataDir, { recursive: true });
  const tmp = `${dataFile}.${process.pid}.tmp`;
  await fs.writeFile(tmp, JSON.stringify(all, null, 2), 'utf8');
  await fs.rename(tmp, dataFile);
}

export async function readSchedule(code) {
  if (token) {
    try {
      const { head } = await blob();
      const meta = await head(`schedules/${code}.json`, { token });
      const response = await fetch(meta.url);
      if (!response.ok) return null;
      return await response.json();
    } catch {
      return null;
    }
  }
  const all = await readLocalAll();
  return all[code] ?? null;
}

export async function writeSchedule(code, payload) {
  const record = {
    ...payload,
    code,
    updatedAt: new Date().toISOString(),
  };
  if (token) {
    const { put } = await blob();
    await put(`schedules/${code}.json`, JSON.stringify(record), {
      access: 'public',
      addRandomSuffix: false,
      allowOverwrite: true,
      contentType: 'application/json',
      token,
    });
    return record;
  }
  const all = await readLocalAll();
  all[code] = record;
  await writeLocalAll(all);
  return record;
}
