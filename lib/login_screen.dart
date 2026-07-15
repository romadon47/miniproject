import 'package:flutter/material.dart';

import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:http/http.dart' as http;

import 'package:my_app/config/app_config.dart';
import 'package:my_app/utils/date_util.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:my_app/screens/home_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();

  final _usernameValueController = TextEditingController();
  final _passwordValueController = TextEditingController();

  bool _isLoading = false;

  Future<(bool, String, String)> _authenRequest() async {
    String username = _usernameValueController.text;
    DateTime now = DateTime.now();
    String formattedDateString = DateUtil.getFormattedDate(now);

    String combinedString = "$username&$formattedDateString";
    print(combinedString);

    String authenRequestString = sha256
        .convert(utf8.encode(combinedString))
        .toString();

    print(authenRequestString);

    final response = await http.post(
      Uri.parse("${AppConfig.apiBaseUri}/authen/authen_request"),
      headers: <String, String>{
        'Content-Type': 'application/json; charset=UTF-8',
      },
      body: jsonEncode(<String, String>{'authen_request': authenRequestString}),
    );

    final json = jsonDecode(response.body);

    print(json);

    return (
      json["isError"] as bool,
      json["data"] as String,
      json["errorMessage"] as String,
    );
  }

  Future<({bool isError, String data, String errorMessage})> _accessRequest(
    String authenToken,
  ) async {
    String username = _usernameValueController.text;
    String password = _passwordValueController.text;
    String passwordEncode = sha256.convert(utf8.encode(password)).toString();
    String combinedString = "$username&$passwordEncode&$authenToken";
    String authenSignature = sha256
        .convert(utf8.encode(combinedString))
        .toString();

    print(combinedString);
    print(authenSignature);

    final response = await http.post(
      Uri.parse("${AppConfig.apiBaseUri}/authen/access_request"),
      headers: <String, String>{
        'Content-Type': 'application/json; charset=UTF-8',
      },
      body: jsonEncode(<String, String>{
        'authen_signature': authenSignature,
        'authen_token': authenToken,
      }),
    );

    final json = jsonDecode(response.body);

    print(json);

    if (!json["isError"]) {
      SharedPreferences prefs = await SharedPreferences.getInstance();

      await prefs.setString("access_token", json["data"]["access_token"]);
      await prefs.setString("username", _usernameValueController.text);
      await prefs.setString("image_url", json["data"]["image_url"]);
    }

    return (
      isError: json["isError"] as bool,
      data: json["data"]["access_token"] as String,
      errorMessage: json["errorMessage"] as String,
    );
  }

  void _doLogin(BuildContext context) async {
    setState(() => _isLoading = true);

    var (isError, authenToken, errorMessage) = await _authenRequest();

    if (isError) {
      setState(() => _isLoading = false);
      showDialog(
        context: context,
        builder: (context) {
          return AlertDialog(content: Text(errorMessage));
        },
      );
    } else {
      var result = await _accessRequest(authenToken);

      setState(() => _isLoading = false);

      if (result.isError) {
        showDialog(
          context: context,
          builder: (context) {
            return AlertDialog(content: Text(result.errorMessage));
          },
        );
      } else {
        print("Login success! access_token: ${result.data}");

        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text("เข้าสู่ระบบสำเร็จ"),
              backgroundColor: Color(0xFF22C55E),
              duration: Duration(seconds: 2),
            ),
          );

          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => const HomeScreen()),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        height: double.infinity,
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF14532D), Color(0xFF22C55E)],
          ),
        ),
        alignment: Alignment.center,
        child: SingleChildScrollView(
          child: Container(
            width: 420,
            margin: const EdgeInsets.symmetric(horizontal: 24),
            padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 36),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.15),
                  blurRadius: 24,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const SizedBox(height: 12),
                  const Text(
                    "ระบบจัดการสวนปาล์มน้ำมันในชุมชน",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF15803D),
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    "Community Palm Oil Plantation Management System",
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                  const SizedBox(height: 28),

                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      "ชื่อผู้ใช้",
                      style: TextStyle(color: Colors.grey[800]),
                    ),
                  ),
                  const SizedBox(height: 6),
                  TextFormField(
                    controller: _usernameValueController,
                    decoration: InputDecoration(
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return "กรุณากรอก Username";
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 18),

                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      "รหัสผ่าน",
                      style: TextStyle(color: Colors.grey[800]),
                    ),
                  ),
                  const SizedBox(height: 6),
                  TextFormField(
                    obscureText: true,
                    controller: _passwordValueController,
                    decoration: InputDecoration(
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return "กรุณากรอก Password";
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 28),

                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF22C55E),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      onPressed: _isLoading
                          ? null
                          : () {
                              if (_formKey.currentState!.validate()) {
                                _doLogin(context);
                              }
                            },
                      child: _isLoading
                          ? const SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2,
                              ),
                            )
                          : const Text(
                              "เข้าสู่ระบบ",
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
