import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

const beePurple = Color(0xFF8000FF);
const beeBlue = Color(0xFF237BFF);
const appBackground = Color(0xFF090914);

// Android emulator -> host computer. For a physical phone, use your computer's
// local network IP address. For production, use your HTTPS backend URL.
const apiBaseUrl = 'http://10.0.2.2:3000';

void main() => runApp(const BeeAiApp());

class BeeAiApp extends StatelessWidget {
  const BeeAiApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'BEE AI',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: appBackground,
        colorScheme: ColorScheme.fromSeed(
          seedColor: beePurple,
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      home: const ChatPage(),
    );
  }
}

class ChatMessage {
  final String role;
  final String content;
  const ChatMessage(this.role, this.content);

  Map<String, String> toJson() => {'role': role, 'content': content};
}

class ChatPage extends StatefulWidget {
  const ChatPage({super.key});

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  final _controller = TextEditingController();
  final _scrollController = ScrollController();
  final List<ChatMessage> _messages = [];
  bool _loading = false;

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final text = _controller.text.trim();
    if (text.isEmpty || _loading) return;

    setState(() {
      _messages.add(ChatMessage('user', text));
      _loading = true;
      _controller.clear();
    });
    _scrollToBottom();

    try {
      final response = await http
          .post(
            Uri.parse('$apiBaseUrl/api/chat'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'messages': _messages.map((message) => message.toJson()).toList(),
            }),
          )
          .timeout(const Duration(seconds: 60));

      final data = jsonDecode(response.body) as Map<String, dynamic>;
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw Exception(data['error'] ?? 'Request failed (${response.statusCode})');
      }
      final reply = data['reply'] as String? ?? 'I could not create a reply.';
      if (!mounted) return;
      setState(() => _messages.add(ChatMessage('assistant', reply)));
    } catch (error) {
      if (!mounted) return;
      setState(() => _messages.add(ChatMessage(
        'assistant',
        'I could not connect. Check that the BEE AI server is running and the API URL is correct.\\n\\n$error',
      )));
    } finally {
      if (mounted) {
        setState(() => _loading = false);
        _scrollToBottom();
      }
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _clearChat() {
    setState(() {
      _messages.clear();
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: appBackground,
        titleSpacing: 18,
        title: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(13),
                gradient: const LinearGradient(colors: [beePurple, beeBlue]),
              ),
              child: const Icon(Icons.hexagon_rounded, color: Colors.white),
            ),
            const SizedBox(width: 11),
            const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('BEE AI', style: TextStyle(fontWeight: FontWeight.w800, letterSpacing: 1)),
                Text('Your personal AI assistant',
                    style: TextStyle(fontSize: 11, color: Colors.white60)),
              ],
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Clear chat',
            onPressed: _messages.isEmpty ? null : _clearChat,
            icon: const Icon(Icons.delete_outline_rounded),
          ),
          const SizedBox(width: 5),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: _messages.isEmpty ? _welcome() : _chatList(),
          ),
          _composer(),
        ],
      ),
    );
  }

  Widget _welcome() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(26),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 76,
              height: 76,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [beePurple, beeBlue],
                ),
                boxShadow: [
                  BoxShadow(color: beePurple.withOpacity(.35), blurRadius: 35),
                ],
              ),
              child: const Icon(Icons.auto_awesome, size: 37, color: Colors.white),
            ),
            const SizedBox(height: 23),
            const Text('Hello! I am BEE AI',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 25, fontWeight: FontWeight.w800)),
            const SizedBox(height: 9),
            const Text(
              'Ask me anything. Let’s make something amazing.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white60, fontSize: 14),
            ),
            const SizedBox(height: 25),
            _suggestion('Explain something to me', Icons.lightbulb_outline),
            _suggestion('Help me write code', Icons.code_rounded),
            _suggestion('Give me creative ideas', Icons.palette_outlined),
          ],
        ),
      ),
    );
  }

  Widget _suggestion(String text, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 9),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () {
          _controller.text = text;
          _send();
        },
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
          decoration: BoxDecoration(
            color: const Color(0xFF141426),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: Colors.white.withOpacity(.07)),
          ),
          child: Row(children: [
            Icon(icon, size: 18, color: const Color(0xFFB58AFF)),
            const SizedBox(width: 11),
            Text(text, style: const TextStyle(fontSize: 13)),
            const Spacer(),
            const Icon(Icons.arrow_outward, size: 15, color: Colors.white38),
          ]),
        ),
      ),
    );
  }

  Widget _chatList() {
    return ListView.builder(
      controller: _scrollController,
      padding: const EdgeInsets.fromLTRB(15, 18, 15, 16),
      itemCount: _messages.length + (_loading ? 1 : 0),
      itemBuilder: (context, index) {
        if (index == _messages.length) {
          return const Padding(
            padding: EdgeInsets.only(top: 12, left: 42),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text('BEE AI is thinking…',
                  style: TextStyle(color: Colors.white54, fontSize: 12)),
            ),
          );
        }
        final message = _messages[index];
        final isUser = message.role == 'user';
        return Align(
          alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
          child: Container(
            constraints: BoxConstraints(
              maxWidth: MediaQuery.of(context).size.width * .84,
            ),
            margin: const EdgeInsets.only(bottom: 13),
            padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 12),
            decoration: BoxDecoration(
              gradient: isUser
                  ? const LinearGradient(colors: [beePurple, Color(0xFF5141C9)])
                  : null,
              color: isUser ? null : const Color(0xFF171728),
              borderRadius: BorderRadius.only(
                topLeft: const Radius.circular(17),
                topRight: const Radius.circular(17),
                bottomLeft: Radius.circular(isUser ? 17 : 5),
                bottomRight: Radius.circular(isUser ? 5 : 17),
              ),
              border: isUser ? null : Border.all(color: Colors.white10),
            ),
            child: SelectableText(
              message.content,
              style: const TextStyle(fontSize: 14, height: 1.45, color: Colors.white),
            ),
          ),
        );
      },
    );
  }

  Widget _composer() {
    return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.fromLTRB(13, 10, 13, 12),
        decoration: const BoxDecoration(
          color: Color(0xFF0E0E1C),
          border: Border(top: BorderSide(color: Colors.white10)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: TextField(
                controller: _controller,
                minLines: 1,
                maxLines: 5,
                textInputAction: TextInputAction.send,
                onSubmitted: (_) => _send(),
                decoration: InputDecoration(
                  hintText: 'Message BEE AI…',
                  hintStyle: const TextStyle(color: Colors.white38, fontSize: 14),
                  filled: true,
                  fillColor: const Color(0xFF19192A),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 17, vertical: 14),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(23),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 9),
            Container(
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(colors: [beePurple, beeBlue]),
              ),
              child: IconButton(
                onPressed: _loading ? null : _send,
                icon: const Icon(Icons.arrow_upward_rounded, color: Colors.white),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
