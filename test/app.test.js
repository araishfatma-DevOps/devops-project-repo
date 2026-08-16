const test = require('node:test');
const assert = require('node:assert/strict');
const request = require('supertest');
const { createApp } = require('../src/app');

test('health and readiness probes return 200', async () => {
  const app = createApp({ logger: { info() {}, error() {} } });
  for (const path of ['/healthz', '/readyz']) {
    const response = await request(app).get(path);
    assert.equal(response.status, 200);
  }
});

test('metrics endpoint exposes Prometheus metrics', async () => {
  const app = createApp({ logger: { info() {}, error() {} } });
  const response = await request(app).get('/metrics');
  assert.equal(response.status, 200);
  assert.match(response.text, /sentinel_http_request_duration_seconds/);
});
