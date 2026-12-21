import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import 'cat_fact.dart';

const Duration timeout = Duration(seconds: 10);

Future<String?> getRandomFact() async {
  try {
    final response = await http
        .get(Uri.parse('https://catfact.ninja/fact'))
        .timeout(timeout);
    if (response.statusCode != 200) {
      throw 'Lỗi máy chủ (mã ${response.statusCode})';
    }
    final catFact = CatFact.fromJson(jsonDecode(response.body));
    return catFact.fact;
  } on SocketException {
    throw 'Không có kết nối mạng';
  } on TimeoutException {
    throw 'Máy chủ phản hồi quá lâu';
  }
}

Future<String?> registerAPI(String email, String password) {
  final url = Uri.parse('https://reqres.in/api/register');
  return _post(url, email, password);
}

Future<String?> loginAPI(String email, String password) {
  final url = Uri.parse('https://reqres.in/api/login');
  return _post(url, email, password);
}

Future<String?> _post(Uri url, String email, String password) async {
  try {
    final response = await http
        .post(
          url,
          headers: {
            'Content-Type': 'application/json',
            'x-api-key': 'reqres-free-v1',
          },
          body: jsonEncode({'email': email, 'password': password}),
        )
        .timeout(timeout);
    if (response.statusCode == 200) {
      return null;
    }
    final data = jsonDecode(response.body);
    return data['error'] ?? 'Thất bại (mã ${response.statusCode})';
  } on SocketException {
    return 'Không có kết nối mạng';
  } on TimeoutException {
    return 'Máy chủ phản hồi quá lâu';
  } catch (e) {
    return 'Đã xảy ra lỗi: $e';
  }
}
