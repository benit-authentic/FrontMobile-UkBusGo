#!/usr/bin/env node

const http = require('http');
const https = require('https');

const apiUrl = new URL(
  process.env.API_BASE_URL || 'http://localhost:5001/api',
);
const transport = apiUrl.protocol === 'https:' ? https : http;
const backendPath = apiUrl.pathname.replace(/\/api\/?$/, '').replace(/\/$/, '');

const tests = [
  { name: 'Health check', path: `${backendPath}/health` },
  { name: 'API documentation', path: `${backendPath}/api/docs` },
];

if (process.env.TEST_PHONE && process.env.TEST_PASSWORD) {
  tests.push({
    name: 'Student login',
    path: `${backendPath}/api/students/login`,
    method: 'POST',
    data: JSON.stringify({
      phone: process.env.TEST_PHONE,
      password: process.env.TEST_PASSWORD,
    }),
    headers: { 'Content-Type': 'application/json' },
  });
}

function runTest(test) {
  return new Promise((resolve) => {
    const startTime = Date.now();
    const request = transport.request(
      {
        hostname: apiUrl.hostname,
        port: apiUrl.port || undefined,
        path: test.path,
        method: test.method || 'GET',
        headers: {
          'User-Agent': 'UK-Bus-API-Test',
          ...test.headers,
        },
      },
      (response) => {
        response.resume();
        response.on('end', () => {
          const duration = Date.now() - startTime;
          const success =
            response.statusCode >= 200 && response.statusCode < 300;

          console.log(`${success ? 'PASS' : 'FAIL'} ${test.name}`);
          console.log(`  Status: ${response.statusCode}`);
          console.log(`  Duration: ${duration}ms`);

          resolve({ success, duration });
        });
      },
    );

    request.on('error', (error) => {
      const duration = Date.now() - startTime;
      console.log(`FAIL ${test.name}`);
      console.log(`  Error: ${error.message}`);
      console.log(`  Duration: ${duration}ms`);
      resolve({ success: false, duration });
    });

    if (test.data) {
      request.write(test.data);
    }

    request.end();
  });
}

async function runAllTests() {
  console.log(`Testing API: ${apiUrl.origin}${apiUrl.pathname}\n`);

  const results = [];
  for (const test of tests) {
    results.push(await runTest(test));
  }

  const successful = results.filter((result) => result.success).length;
  const averageDuration = Math.round(
    results.reduce((total, result) => total + result.duration, 0) /
      results.length,
  );

  console.log(`\nResults: ${successful}/${results.length} passed`);
  console.log(`Average response time: ${averageDuration}ms`);
  process.exitCode = successful === results.length ? 0 : 1;
}

runAllTests().catch((error) => {
  console.error('API tests could not be completed:', error);
  process.exitCode = 1;
});
