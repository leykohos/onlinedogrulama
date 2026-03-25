import 'dart:async';
import 'package:flutter/material.dart';
import 'package:socket_io_client/socket_io_client.dart' as IO;
import 'dart:io';

class VerificationScreen extends StatefulWidget {
  const VerificationScreen({super.key});

  @override
  State<VerificationScreen> createState() => _VerificationScreenState();
}

class _VerificationScreenState extends State<VerificationScreen> {
  late IO.Socket socket;
  bool isConnected = false;
  
  String? currentRequestId;
  DateTime? expiresAt;
  int secondsRemaining = 0;

  // Use 10.0.2.2 for Android Emulator, or your local network IP (e.g., 192.168.1.X) for physical device.
  // For Windows desktop development, localhost works.
  final String serverUrl = Platform.isAndroid ? 'http://10.0.2.2:3000' : 'http://localhost:3000';

  @override
  void initState() {
    super.initState();
    _connectSocket();
  }

  void _connectSocket() {
    socket = IO.io(serverUrl, <String, dynamic>{
      'transports': ['websocket'],
      'autoConnect': false,
    });

    socket.connect();

    socket.onConnect((_) {
      print('Connected to socket server');
      setState(() {
        isConnected = true;
      });
    });

    socket.onDisconnect((_) {
      print('Disconnected from socket server');
      setState(() {
        isConnected = false;
        _clearCurrentRequest();
      });
    });

    socket.on('login_requested', (data) {
      print('Login requested: $data');
      if (mounted) {
        setState(() {
          currentRequestId = data['requestId'];
          expiresAt = DateTime.fromMillisecondsSinceEpoch(data['expiresAt']);
        });
      }
    });

    socket.on('timer_tick', (data) {
      if (mounted && currentRequestId != null && data['requestId'] == currentRequestId) {
        setState(() {
          secondsRemaining = data['secondsRemaining'];
        });
      }
    });

    // Handle case where request expires on server side
    socket.on('login_expired', (data) {
      if (data['requestId'] == currentRequestId) {
        _clearCurrentRequest();
        _showSnackBar('Giriş isteğinin süresi doldu.');
      }
    });
  }

  void _clearCurrentRequest() {
    if (mounted) {
      setState(() {
        currentRequestId = null;
        expiresAt = null;
        secondsRemaining = 0;
      });
    }
  }

  void _approveRequest() {
    if (currentRequestId != null) {
      socket.emit('approve_login', {'requestId': currentRequestId});
      _clearCurrentRequest();
      _showSnackBar('Giriş onaylandı.');
    }
  }

  void _rejectRequest() {
    if (currentRequestId != null) {
      socket.emit('reject_login', {'requestId': currentRequestId});
      _clearCurrentRequest();
      _showSnackBar('Giriş reddedildi.');
    }
  }

  void _showSnackBar(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message)),
      );
    }
  }

  @override
  void dispose() {
    socket.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Kimlik Doğrulama', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: Theme.of(context).colorScheme.primary,
        centerTitle: true,
      ),
      body: SafeArea(
        child: Column(
          children: [
            _buildConnectionStatus(),
            Expanded(
              child: currentRequestId == null
                  ? _buildWaitingScreen()
                  : _buildApprovalScreen(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildConnectionStatus() {
    return Container(
      width: double.infinity,
      color: isConnected ? Colors.green.shade100 : Colors.red.shade100,
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Text(
        isConnected ? 'Sunucuya Bağlı' : 'Sunucuya Bağlanılıyor...',
        textAlign: TextAlign.center,
        style: TextStyle(
          color: isConnected ? Colors.green.shade800 : Colors.red.shade800,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildWaitingScreen() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.security, size: 80, color: Colors.grey.shade400),
          const SizedBox(height: 24),
          Text(
            'Bekleyen Onay Yok',
            style: TextStyle(fontSize: 20, color: Colors.grey.shade600, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          Text(
            'Web sitesinden giriş yapıldığında\nburada onay ekranı belirecektir.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.grey.shade500),
          ),
        ],
      ),
    );
  }

  Widget _buildApprovalScreen() {
    // Calculate progress for circular indicator (60 seconds total)
    final progress = secondsRemaining / 60.0;

    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.warning_amber_rounded, size: 64, color: Colors.orange),
          const SizedBox(height: 24),
          const Text(
            'Giriş İsteği Doğrulaması',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          const Text(
            'Tarayıcıdan hesabınıza giriş yapılmaya çalışılıyor. Bu işlemi siz mi gerçekleştiriyorsunuz?',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 16, color: Colors.black87),
          ),
          const SizedBox(height: 40),
          
          // Timer UI
          Stack(
            alignment: Alignment.center,
            children: [
              SizedBox(
                width: 120,
                height: 120,
                child: CircularProgressIndicator(
                  value: progress,
                  strokeWidth: 8,
                  backgroundColor: Colors.grey.shade200,
                  color: progress > 0.3 ? Colors.blue : Colors.red,
                ),
              ),
              Text(
                '$secondsRemaining',
                style: const TextStyle(fontSize: 36, fontWeight: FontWeight.bold, color: Colors.blue),
              ),
            ],
          ),
          
          const SizedBox(height: 16),
          const Text('Kalan Süre', style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold)),
          
          const SizedBox(height: 48),
          
          // Action Buttons
          Row(
            children: [
              Expanded(
                child: ElevatedButton(
                  onPressed: _rejectRequest,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: Colors.red,
                    side: const BorderSide(color: Colors.red, width: 2),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: const Text('REDDET', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: ElevatedButton(
                  onPressed: _approveRequest,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: const Text('ONAYLA', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          )
        ],
      ),
    );
  }
}
