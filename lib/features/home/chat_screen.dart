import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import '../../core/models/user_health_data.dart';
import '../../core/services/gemini_service.dart';

class ChatScreen extends StatefulWidget {
  final UserHealthData user;
  final String phase;

  const ChatScreen({super.key, required this.user, required this.phase});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final List<Content> _history = []; // History for the API
  final List<Map<String, String>> _messages = []; // History for the UI (simple maps)
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _initializeChat();
  }

  void _initializeChat() {
    // Hidden system context
    final contextMsg = "System Context: User is in ${widget.phase}. "
        "Conditions: ${widget.user.conditions.join(', ')}. "
        "Act as a helpful wellness assistant.";
    
    // We don't show this to the user, but we add it to history as a "user" prompt 
    // or we can just prepend it to the first message logic.
    // simpler: Add it as the first User 'Content' but don't show in UI list.
    _history.add(Content.text(contextMsg));
    
    // Add initial AI greeting
    setState(() {
      _messages.add({
        'role': 'ai', 
        'text': 'Hello ${widget.user.name}! I know you are in your ${widget.phase}. How are you feeling today?'
      });
      // Synchronize AIP history? No, the model didn't generate this.
      // We'll just append it to history as 'model' content so the AI knows it "said" it.
      _history.add(Content.model([TextPart('Hello ${widget.user.name}! I know you are in your ${widget.phase}. How are you feeling today?')]));
    });
  }

  void _sendMessage() async {
    if (_controller.text.isEmpty) return;

    final userText = _controller.text;
    setState(() {
      _messages.add({'role': 'user', 'text': userText});
      _isLoading = true;
    });
    _controller.clear();
    _scrollToBottom();

    final gemini = GeminiService();
    // Logic: 
    // The history contains "System Context" (User), "Greeting" (Model).
    // Now we add the new "User Question" (User) -> call API -> get "Reply" (Model).
    
    // Note: We don't add the user text to _history HERE strictly, 
    // because continueChat takes (history BEFORE current msg, current msg).
    // Or we designed continueChat to take (full history including current).
    // Let's check my implementation: "List.from(history)..add(Content.text(message))"
    // So pass the OLD history, and the NEW message.
    
    String response = await gemini.continueChat(_history, userText);

    // Update history for NEXT turn
    _history.add(Content.text(userText));
    _history.add(Content.model([TextPart(response)]));

    if (mounted) {
      setState(() {
        _messages.add({'role': 'ai', 'text': response});
        _isLoading = false;
      });
      _scrollToBottom();
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
       if (_scrollController.hasClients) {
         _scrollController.animateTo(
           _scrollController.position.maxScrollExtent, 
           duration: const Duration(milliseconds: 300), 
           curve: Curves.easeOut
         );
       }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Wellness Chat")),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.all(16),
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                final msg = _messages[index];
                final isUser = msg['role'] == 'user';
                return Align(
                  alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
                  child: Container(
                    margin: const EdgeInsets.symmetric(vertical: 4),
                    padding: const EdgeInsets.all(12),
                    constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.8),
                    decoration: BoxDecoration(
                      color: isUser ? Colors.pinkAccent : Colors.grey[200],
                      borderRadius: BorderRadius.circular(16).copyWith(
                        bottomRight: isUser ? const Radius.circular(0) : null,
                        bottomLeft: !isUser ? const Radius.circular(0) : null
                      ),
                    ),
                    child: isUser 
                      ? Text(msg['text']!, style: const TextStyle(color: Colors.white))
                      : MarkdownBody(data: msg['text']!), // AI uses markdown
                  ),
                );
              },
            ),
          ),
          if (_isLoading) const LinearProgressIndicator(),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    decoration: const InputDecoration(
                      hintText: "Tell me how you feel...",
                      border: OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(25))),
                      contentPadding: EdgeInsets.symmetric(horizontal: 20, vertical: 10)
                    ),
                    onSubmitted: (_) => _sendMessage(),
                  ),
                ),
                const SizedBox(width: 8),
                FloatingActionButton(
                  onPressed: _sendMessage,
                  mini: true,
                  child: const Icon(Icons.send),
                )
              ],
            ),
          )
        ],
      ),
    );
  }
}
