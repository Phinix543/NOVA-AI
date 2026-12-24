import 'package:flutter/material.dart';
import '../../services/nova_language.dart';
import '../../core/personality/nova_personality.dart';

const Color novaEmerald = Color(0xFF00D68F);
const Color novaCyan = Color(0xFF00D9E8);
const Color novaPanel = Color(0xFF101B20);

class NovaChatPage extends StatefulWidget {
  const NovaChatPage({super.key});

  @override
  State<NovaChatPage> createState() => _NovaChatPageState();
}

class _NovaChatPageState extends State<NovaChatPage> {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final List<_ChatMessage> _messages = [];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_messages.isEmpty) {
      final language = Localizations.localeOf(context).languageCode;
      _messages.add(_ChatMessage(
        text: NovaPersonality.greeting(language),
        fromUser: false,
      ));
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _sendMessage() {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    setState(() {
      _messages.add(_ChatMessage(text: text, fromUser: true));
      final language = Localizations.localeOf(context).languageCode;
      _messages.add(_ChatMessage(
        text: NovaPersonality.offlineReply(language),
        fromUser: false,
      ));
      _controller.clear();
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 10),
        child: Row(children: [
          const Icon(Icons.forum_rounded, color: novaCyan),
          const SizedBox(width: 10),
          const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(novaText(context, 'Obrolan NOVA', 'NOVA Chat'), style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w800)),
            Text(novaText(context, 'Sesi lokal', 'Local session'), style: const TextStyle(color: Colors.white54, fontSize: 12)),
          ])),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.orange.withOpacity(.10),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.orange.withOpacity(.35)),
            ),
            child: Text(novaText(context, 'AI belum terhubung', 'AI not connected'), style: const TextStyle(color: Colors.orange, fontSize: 10)),
          ),
        ]),
      ),
      Expanded(
        child: ListView.builder(
          controller: _scrollController,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          itemCount: _messages.length,
          itemBuilder: (context, index) => _bubble(_messages[index]),
        ),
      ),
      Padding(
        padding: const EdgeInsets.fromLTRB(14, 8, 14, 14),
        child: Container(
          padding: const EdgeInsets.fromLTRB(12, 5, 5, 5),
          decoration: BoxDecoration(
            color: novaPanel,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: novaEmerald.withOpacity(.28)),
          ),
          child: Row(children: [
            const Icon(Icons.add_circle_outline, color: Colors.white54),
            const SizedBox(width: 8),
            Expanded(
              child: TextField(
                controller: _controller,
                minLines: 1,
                maxLines: 4,
                textInputAction: TextInputAction.send,
                onSubmitted: (_) => _sendMessage(),
                decoration: const InputDecoration(
                  hintText: novaText(context, 'Tulis pesan untuk NOVA...', 'Write a message to NOVA...'),
                  border: InputBorder.none,
                  isDense: true,
                ),
              ),
            ),
            IconButton.filled(
              onPressed: _sendMessage,
              style: IconButton.styleFrom(backgroundColor: novaEmerald, foregroundColor: Colors.black),
              icon: const Icon(Icons.arrow_upward_rounded),
              tooltip: 'Kirim pesan',
            ),
          ]),
        ),
      ),
    ]);
  }

  Widget _bubble(_ChatMessage message) {
    return Align(
      alignment: message.fromUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 560),
        margin: const EdgeInsets.symmetric(vertical: 6),
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 12),
        decoration: BoxDecoration(
          color: message.fromUser ? const Color(0xFF124638) : novaPanel,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(18),
            topRight: const Radius.circular(18),
            bottomLeft: Radius.circular(message.fromUser ? 18 : 5),
            bottomRight: Radius.circular(message.fromUser ? 5 : 18),
          ),
          border: Border.all(color: (message.fromUser ? novaEmerald : novaCyan).withOpacity(.20)),
        ),
        child: Text(message.text, style: const TextStyle(height: 1.45)),
      ),
    );
  }
}

class _ChatMessage {
  final String text;
  final bool fromUser;
  const _ChatMessage({required this.text, required this.fromUser});
}
