import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import '../config/api_config.dart';

class ApiTestScreen extends StatefulWidget {
  const ApiTestScreen({Key? key}) : super(key: key);

  @override
  State<ApiTestScreen> createState() => _ApiTestScreenState();
}

class _ApiTestScreenState extends State<ApiTestScreen> {
  final Dio _dio = Dio();
  List<Map<String, dynamic>> _testResults = [];
  bool _isLoading = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Test API Railway'),
        backgroundColor: Colors.blue,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Configuration API',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text('URL: ${ApiConfig.getBaseUrl()}'),
                    const SizedBox(height: 8),
                    Text('Health Check: ${ApiConfig.healthCheck}'),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _isLoading ? null : _runTests,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue,
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              child: _isLoading
                  ? const CircularProgressIndicator(color: Colors.white)
                  : const Text(
                      'Tester la connexion Railway',
                      style: TextStyle(color: Colors.white),
                    ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: ListView.builder(
                itemCount: _testResults.length,
                itemBuilder: (context, index) {
                  final result = _testResults[index];
                  return Card(
                    margin: const EdgeInsets.only(bottom: 8),
                    child: ListTile(
                      leading: Icon(
                        result['success'] ? Icons.check_circle : Icons.error,
                        color: result['success'] ? Colors.green : Colors.red,
                      ),
                      title: Text(result['endpoint']),
                      subtitle: Text(result['message']),
                      trailing: result['duration'] != null
                          ? Text('${result['duration']}ms')
                          : null,
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _runTests() async {
    setState(() {
      _isLoading = true;
      _testResults.clear();
    });

    final tests = [
      {
        'name': 'Health Check',
        'url': ApiConfig.healthCheck,
        'method': 'GET',
      },
      {
        'name': 'API Documentation',
        'url': ApiConfig.documentation,
        'method': 'GET',
      },
      {
        'name': 'Students Login (Test)',
        'url': ApiConfig.studentsLogin,
        'method': 'POST',
        'data': {
          'phone': '90000001',
          'password': 'student123',
        },
      },
    ];

    for (final test in tests) {
      await _runSingleTest(test);
    }

    setState(() {
      _isLoading = false;
    });
  }

  Future<void> _runSingleTest(Map<String, dynamic> test) async {
    final stopwatch = Stopwatch()..start();
    
    try {
      late Response response;
      
      if (test['method'] == 'GET') {
        response = await _dio.get(test['url']);
      } else if (test['method'] == 'POST') {
        response = await _dio.post(
          test['url'],
          data: test['data'],
          options: Options(
            headers: ApiConfig.defaultHeaders,
          ),
        );
      }
      
      stopwatch.stop();
      
      setState(() {
        _testResults.add({
          'endpoint': test['name'],
          'success': response.statusCode == 200,
          'message': 'Success (${response.statusCode})',
          'duration': stopwatch.elapsedMilliseconds,
        });
      });
      
    } catch (e) {
      stopwatch.stop();
      
      setState(() {
        _testResults.add({
          'endpoint': test['name'],
          'success': false,
          'message': 'Error: ${e.toString()}',
          'duration': stopwatch.elapsedMilliseconds,
        });
      });
    }
  }
}
