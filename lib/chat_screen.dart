import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  static const _channel = MethodChannel('com.example.chatbot/channel');
  final TextEditingController _controller = TextEditingController();
  final List<String> _messages = [];
  String? _selectedOption;

  @override
  void initState() {
    super.initState();
    _initializeChatbot();
  }

  Future<void> _initializeChatbot() async {
    try {
      final String welcomeMessage = await _channel.invokeMethod(
        'initializeChatbot',
      );
      _addMessage("Bot: $welcomeMessage");
    } on PlatformException catch (e) {
      _addMessage("Error: ${e.message}");
    }
  }

  Future<void> _sendMessage() async {
    if (_controller.text.isEmpty) return;

    final message = _controller.text;
    _addMessage("You: $message");
    _controller.clear();

    try {
      final String response = await _channel.invokeMethod('processMessage', {
        'message': message,
      });

      _processBotResponse(response);
    } on PlatformException catch (e) {
      _addMessage("Error: ${e.message}");
    }
  }

  void _processBotResponse(String response) {
    if (response.startsWith("OPTION_SELECTED:")) {
      final parts = response.split('|');
      final option = parts[0].replaceFirst("OPTION_SELECTED:", "");
      final message = parts.length > 1 ? parts[1] : "";

      setState(() => _selectedOption = option);
      _addMessage("Bot: $message");
    } else {
      _addMessage("Bot: $response");
    }
  }

  void _addMessage(String text) {
    setState(() {
      _messages.add(text);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Chatbot Demo'),
        actions: [
          if (_selectedOption != null)
            Padding(
              padding: const EdgeInsets.only(right: 16),
              child: Center(
                child: Chip(
                  label: Text(
                    _selectedOption!.replaceAll('_', ' '),
                    style: const TextStyle(color: Colors.white),
                  ),
                  backgroundColor: Colors.blue.shade700,
                ),
              ),
            ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(8),
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: _messages[index].startsWith("You:")
                          ? Colors.blue.shade100
                          : Colors.grey.shade200,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      _messages[index],
                      style: const TextStyle(fontSize: 16),
                    ),
                  ),
                );
              },
            ),
          ),
          _buildInputField(),
        ],
      ),
    );
  }

  Widget _buildInputField() {
    return Padding(
      padding: const EdgeInsets.all(8),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _controller,
              decoration: InputDecoration(
                hintText: 'Type your message...',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
              ),
              onSubmitted: (_) => _sendMessage(),
            ),
          ),
          const SizedBox(width: 8),
          FloatingActionButton(
            mini: true,
            onPressed: _sendMessage,
            child: const Icon(Icons.send),
          ),
        ],
      ),
    );
  }
}
