const express = require('express');
const client = require('prom-client');
const pino = require('pino');

const register = new client.Registry();
client.collectDefaultMetrics({ register, prefix: 'sentinel_' });
const httpDuration = new client.Histogram({
  name: 'sentinel_http_request_duration_seconds',
  help: 'HTTP request duration in seconds',
  labelNames: ['method', 'route', 'status_code'],
  buckets: [0.005, 0.01, 0.05, 0.1, 0.5, 1]
});
register.registerMetric(httpDuration);

function createApp({ logger = pino({ level: process.env.LOG_LEVEL || 'info' }) } = {}) {
  const app = express();
  app.disable('x-powered-by');
  app.use(express.json());
  app.use((req, res, next) => {
    const end = httpDuration.startTimer();
    res.on('finish', () => {
      end({ method: req.method, route: req.route?.path || req.path, status_code: res.statusCode });
      logger.info({ method: req.method, path: req.path, statusCode: res.statusCode }, 'request completed');
    });
    next();
  });

  app.get('/', (_req, res) => res.json({ service: process.env.SERVICE_NAME || 'sentinel-api', status: 'ok', version: process.env.APP_VERSION || 'dev' }));
  app.get('/healthz', (_req, res) => res.status(200).json({ status: 'healthy' }));
  app.get('/readyz', (_req, res) => res.status(200).json({ status: 'ready' }));
  app.get('/metrics', async (_req, res, next) => {
    try { res.set('Content-Type', register.contentType); res.end(await register.metrics()); } catch (error) { next(error); }
  });
  app.use((error, _req, res, _next) => { logger.error(error, 'unhandled error'); res.status(500).json({ error: 'internal_error' }); });
  return app;
}

module.exports = { createApp };
