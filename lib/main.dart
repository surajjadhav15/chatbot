import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class MyHomePage extends StatefulWidget {
  static const platform = MethodChannel('com.example.new_chatbot/channel');

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  String _selectedOption = "No selection yet";

  Future<void> _launchChatbot() async {
    try {
      await MyHomePage.platform.invokeMethod("launchChatbot");
    } on PlatformException catch (e) {
      print("Failed to launch chatbot: ${e.message}");
    }
  }

  @override
  void initState() {
    super.initState();

    MyHomePage.platform.setMethodCallHandler((call) async {
      if (call.method == "userSelectedOption") {
        setState(() {
          _selectedOption = call.arguments as String;
        });
        print("User selected: $_selectedOption");
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Flutter Main Screen")),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text("Last Selected: $_selectedOption"),
            ElevatedButton(
              onPressed: _launchChatbot,
              child: Text("Open Kotlin Chatbot"),
            ),
          ],
        ),
      ),
    );
  }
}

void main() => runApp(MaterialApp(home: MyHomePage()));
