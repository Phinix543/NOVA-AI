import 'package:flutter/material.dart';

import '../../core/intelligence/nova_openrouter_provider.dart';
import '../../services/nova_language.dart';

class AurevaAiConnectionCard extends StatefulWidget {
  const AurevaAiConnectionCard({super.key});

  @override
  State<AurevaAiConnectionCard> createState() => _AurevaAiConnectionCardState();
}

class _AurevaAiConnectionCardState extends State<AurevaAiConnectionCard> {
  final AurevaOpenRouterProvider _provider = AurevaOpenRouterProvider();
  final TextEditingController _apiKeyController = TextEditingController();
  bool _configured = false;
  bool _loading = true;
  bool _saving = false;
  bool _obscureKey = true;

  @override
  void initState() {
    super.initState();
    _loadStatus();
  }

  @override
  void dispose() {
    _apiKeyController.dispose();
    _provider.close();
    super.dispose();
  }

  Future<void> _loadStatus() async {
    final configured = await _provider.hasApiKey();
    if (!mounted) return;
    setState(() {
      _configured = configured;
      _loading = false;
    });
  }

  Future<void> _saveKey() async {
    final key = _apiKeyController.text.trim();
    if (key.isEmpty) {
      _showMessage(novaText(context, 'Masukkan API key terlebih dahulu.',
          'Enter an API key first.'));
      return;
    }
    setState(() => _saving = true);
    try {
      await _provider.saveApiKey(key);
      _apiKeyController.clear();
      if (!mounted) return;
      setState(() {
        _configured = true;
        _saving = false;
      });
      _showMessage(novaText(context, 'API key disimpan dengan aman di perangkat ini.',
          'API key securely saved on this device.'));
    } catch (error) {
      if (!mounted) return;
      setState(() => _saving = false);
      _showMessage('${novaText(context, 'Gagal menyimpan', 'Could not save')}: $error');
    }
  }

  Future<void> _removeKey() async {
    setState(() => _saving = true);
    try {
      await _provider.clearApiKey();
      if (!mounted) return;
      setState(() {
        _configured = false;
        _saving = false;
      });
      _showMessage(novaText(context, 'Koneksi cloud dinonaktifkan.',
          'Cloud connection disabled.'));
    } catch (error) {
      if (!mounted) return;
      setState(() => _saving = false);
      _showMessage('${novaText(context, 'Gagal menghapus', 'Could not remove')}: $error');
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 8, 14, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Expanded(
              child: Text(
                _loading
                    ? novaText(context, 'Memeriksa koneksi...', 'Checking connection...')
                    : _configured
                        ? novaText(context, 'OpenRouter terhubung • API key tersimpan',
                            'OpenRouter configured • API key saved')
                        : novaText(context, 'Belum dikonfigurasi',
                            'Not configured'),
                style: TextStyle(
                  color: _configured ? const Color(0xFF00D68F) : Colors.orangeAccent,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            if (_loading)
              const SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
          ]),
          const SizedBox(height: 8),
          Text(
            novaText(
              context,
              'Hubungkan model cloud AUREVA melalui OpenRouter. Pesan Chat akan dikirim ke penyedia eksternal setelah koneksi diaktifkan. Jangan kirim kata sandi, kode OTP, atau informasi rahasia.',
              'Connect AUREVA to OpenRouter. Chat messages will be sent to an external provider after you enable the connection. Never send passwords, OTP codes, or confidential information.',
            ),
            style: const TextStyle(color: Colors.white60, fontSize: 11, height: 1.45),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _apiKeyController,
            obscureText: _obscureKey,
            autocorrect: false,
            enableSuggestions: false,
            decoration: InputDecoration(
              labelText: novaText(context, 'OpenRouter API key', 'OpenRouter API key'),
              hintText: 'sk-or-v1-...',
              isDense: true,
              filled: true,
              fillColor: const Color(0xFF091317),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: const Color(0xFF00D68F).withOpacity(.25)),
              ),
              suffixIcon: IconButton(
                tooltip: _obscureKey ? 'Show key' : 'Hide key',
                onPressed: () => setState(() => _obscureKey = !_obscureKey),
                icon: Icon(_obscureKey ? Icons.visibility_outlined : Icons.visibility_off_outlined),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Row(children: [
            Expanded(
              child: FilledButton(
                onPressed: _saving || _loading ? null : _saveKey,
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFF00D68F),
                  foregroundColor: Colors.black,
                ),
                child: Text(_saving
                    ? novaText(context, 'Menyimpan...', 'Saving...')
                    : novaText(context, 'Simpan API key', 'Save API key')),
              ),
            ),
            if (_configured) ...[
              const SizedBox(width: 8),
              OutlinedButton(
                onPressed: _saving ? null : _removeKey,
                child: Text(novaText(context, 'Hapus', 'Remove')),
              ),
            ],
          ]),
          const SizedBox(height: 10),
          Text(
            novaText(
              context,
              'Model awal: ${AurevaOpenRouterProvider.defaultModel}. Ketersediaan model mengikuti OpenRouter. Jangan bagikan API key kepada siapa pun.',
              'Default model: ${AurevaOpenRouterProvider.defaultModel}. Model availability is controlled by OpenRouter. Never share your API key.',
            ),
            style: const TextStyle(color: Colors.white38, fontSize: 10, height: 1.4),
          ),
        ],
      ),
    );
  }
}
