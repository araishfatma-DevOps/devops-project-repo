const baseUrl = process.env.BASE_URL || 'http://localhost:3000';

async function check(path) {
  const response = await fetch(`${baseUrl}${path}`);
  if (!response.ok) throw new Error(`${path} returned ${response.status}`);
  process.stdout.write(`PASS ${path}\n`);
}

Promise.all(['/healthz', '/readyz', '/metrics'].map(check)).catch((error) => {
  process.stderr.write(`SMOKE TEST FAILED: ${error.message}\n`);
  process.exit(1);
});
