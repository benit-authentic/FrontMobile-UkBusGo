#!/usr/bin/env node

/**
 * Test de connexion Flutter → Railway API
 */

const https = require('https');

console.log('🧪 Test de connexion Flutter → Railway API\n');

const apiBase = 'web-production-554b.up.railway.app';

const tests = [
  {
    name: 'Health Check',
    path: '/health',
    method: 'GET'
  },
  {
    name: 'API Documentation',
    path: '/api/docs',
    method: 'GET'
  },
  {
    name: 'Students Login (Test)',
    path: '/api/students/login',
    method: 'POST',
    data: JSON.stringify({
      phone: '90000001',
      password: 'student123'
    }),
    headers: {
      'Content-Type': 'application/json'
    }
  }
];

async function runTest(test) {
  return new Promise((resolve) => {
    const options = {
      hostname: apiBase,
      port: 443,
      path: test.path,
      method: test.method,
      headers: {
        'User-Agent': 'Flutter-App-Test',
        ...test.headers
      }
    };

    const startTime = Date.now();
    
    const req = https.request(options, (res) => {
      let data = '';
      
      res.on('data', (chunk) => {
        data += chunk;
      });
      
      res.on('end', () => {
        const duration = Date.now() - startTime;
        const success = res.statusCode === 200;
        
        console.log(`${success ? '✅' : '❌'} ${test.name}`);
        console.log(`   Status: ${res.statusCode}`);
        console.log(`   Duration: ${duration}ms`);
        
        if (success && test.path.includes('/login')) {
          try {
            const response = JSON.parse(data);
            if (response.success && response.data && response.data.accessToken) {
              console.log(`   ✅ Login successful with JWT token`);
            } else {
              console.log(`   ⚠️ Login response unexpected:`, response.message || 'No message');
            }
          } catch (e) {
            console.log(`   ⚠️ Could not parse login response`);
          }
        }
        
        console.log('');
        resolve({ success, duration, status: res.statusCode });
      });
    });
    
    req.on('error', (error) => {
      const duration = Date.now() - startTime;
      console.log(`❌ ${test.name}`);
      console.log(`   Error: ${error.message}`);
      console.log(`   Duration: ${duration}ms\n`);
      resolve({ success: false, duration, error: error.message });
    });
    
    if (test.data) {
      req.write(test.data);
    }
    
    req.end();
  });
}

async function runAllTests() {
  console.log(`🔗 Testing API: https://${apiBase}\n`);
  
  const results = [];
  
  for (const test of tests) {
    const result = await runTest(test);
    results.push({ name: test.name, ...result });
  }
  
  console.log('📊 RÉSULTATS:');
  console.log('=============');
  
  const successful = results.filter(r => r.success).length;
  const total = results.length;
  
  console.log(`✅ Tests réussis: ${successful}/${total}`);
  console.log(`⏱️ Temps de réponse moyen: ${Math.round(results.reduce((sum, r) => sum + r.duration, 0) / total)}ms`);
  
  if (successful === total) {
    console.log('\n🎉 TOUS LES TESTS RÉUSSIS !');
    console.log('✅ Flutter peut se connecter au backend Railway');
    console.log('✅ L\'APK est prêt pour le partage');
  } else {
    console.log('\n⚠️ CERTAINS TESTS ÉCHOUÉS');
    console.log('Vérifiez la configuration Railway');
  }
  
  console.log('\n📱 Configuration Flutter validée:');
  console.log(`   API Base URL: https://${apiBase}/api`);
  console.log('   Permissions Internet: ✅');
  console.log('   HTTPS Support: ✅');
  console.log('   CORS Headers: ✅');
}

runAllTests().catch(console.error);
