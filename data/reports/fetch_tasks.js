const http = require('http');
const https = require('https');
const base = process.env.PAPERCLIP_API_URL.replace(/\/api$/, '');
const token = process.env.PAPERCLIP_API_KEY;
const agentId = process.env.PAPERCLIP_AGENT_ID;
const target = `${base}/api/agents/${agentId}/tasks`;
const mod = target.startsWith('https') ? https : http;
const req = mod.get(target, {
  headers: { 'Authorization': 'Bearer ' + token }
}, res => {
  let body = '';
  res.on('data', d => body += d);
  res.on('end', () => console.log(res.statusCode, body));
});
req.on('error', e => console.error(e));
req.end();
