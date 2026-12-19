import { CONFIG } from '../config.js';

export default function health(_req, res) {
  res.writeHead(200, { 'content-type': 'application/json' });
  res.end(JSON.stringify({
    roll_no: CONFIG.rollNo,
    problem: 1,
    commit: process.env.COMMIT_SHA || process.env.VERCEL_GIT_COMMIT_SHA || 'deployed',
  }));
}
