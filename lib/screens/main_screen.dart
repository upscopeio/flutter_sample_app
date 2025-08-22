import 'package:flutter/material.dart';
import 'package:upscope_flutter/upscope_flutter.dart';
import 'dashboard_screen.dart';
import 'portfolio_screen.dart';
import 'watchlist_screen.dart';
import 'trade_screen.dart';
import '../examples/isolate_examples.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _selectedIndex = 0;
  bool _isConnectedToUpscope = false;
  String? _lookupCode;
  UpscopeManager? _upscopeManager;

  final List<Widget> _screens = [
    const DashboardScreen(),
    const PortfolioScreen(),
    const WatchlistScreen(),
    const TradeScreen(),
    const IsolateExamplesScreen(),
  ];

  @override
  void initState() {
    super.initState();
    _initializeUpscope();
  }

  Future<void> _initializeUpscope() async {
    try {
      final config = UpscopeConfiguration(
        beta: true,
        requireAuthorizationForSession: true,
        autoconnect: true,
        showUpscopeLink: true,
      );

      _upscopeManager = await Upscope.initialize(
        'La2Vsq48ku',
        uniqueId: 'user-${DateTime.now().millisecondsSinceEpoch}',
        tags: ["mobile", "flutter"],
        config: config,
      );
      _upscopeManager?.enableLogging = true;
      _subscribeToUpscopeEvents();
    } catch (e) {
      debugPrint('Error initializing Upscope: $e');
    }
  }

  void _subscribeToUpscopeEvents() {
    if (_upscopeManager == null) return;

    try {
      _upscopeManager!.subscribeToLookupCode((lookupCode) {
        if (mounted) {
          setState(() {
            _lookupCode = lookupCode;
          });
        }
      });

      _upscopeManager!.subscribeToIsRecording((isRecording) {
        debugPrint("Recording status changed: $isRecording");
      });

      _upscopeManager!.subscribeToIsConnected((connected) {
        debugPrint("Connection status changed: $connected");
        if (mounted) {
          setState(() {
            _isConnectedToUpscope = connected;
          });
        }
      });
    } catch (e) {
      debugPrint('Error subscribing to Upscope events: $e');
    }
  }

  Future<void> _toggleUpscope() async {
    if (_upscopeManager == null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Upscope not initialized')),
        );
      }
      return;
    }

    try {
      if (_isConnectedToUpscope) {
        // Disconnect from Upscope
        await _upscopeManager!.stopSession();
        if (mounted) {
          setState(() {
            _isConnectedToUpscope = false;
            _lookupCode = null;
          });
        }
      } else {
        // Connect to Upscope
        final lookupCode = await _upscopeManager!.getLookupCode();
        if (mounted) {
          setState(() {
            _isConnectedToUpscope = true;
            _lookupCode = lookupCode;
          });
          // Show lookup code in alert dialog
          if (lookupCode != null) {
            _showLookupCodeDialog(lookupCode);
          }
        }
      }
    } catch (e) {
      debugPrint('Error toggling Upscope connection: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to toggle Upscope connection: $e')),
        );
      }
    }
  }

  void _showLookupCodeDialog(String lookupCode) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Upscope Lookup Code'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Share this code with support:'),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.green.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: Colors.green.withValues(alpha: 0.3),
                  ),
                ),
                child: SelectableText(
                  lookupCode,
                  style: const TextStyle(
                    fontSize: 18,
                    fontFamily: 'monospace',
                    fontWeight: FontWeight.bold,
                    color: Colors.green,
                  ),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('OK'),
            ),
          ],
        );
      },
    );
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          Expanded(child: _screens[_selectedIndex]),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            child: ElevatedButton(
              onPressed: _toggleUpscope,
              style: ElevatedButton.styleFrom(
                backgroundColor:
                    _isConnectedToUpscope ? Colors.red : Colors.blue,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              child: Text(
                _isConnectedToUpscope ? 'End Session' : 'Connect to Upscope',
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
        backgroundColor: const Color(0xFF2D2D2D),
        selectedItemColor: Colors.blue,
        unselectedItemColor: Colors.grey,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.dashboard),
            label: 'Dashboard',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.pie_chart),
            label: 'Portfolio',
          ),
          BottomNavigationBarItem(icon: Icon(Icons.list), label: 'Watchlist'),
          BottomNavigationBarItem(icon: Icon(Icons.swap_horiz), label: 'Trade'),
          BottomNavigationBarItem(icon: Icon(Icons.code), label: 'Isolates'),
        ],
      ),
    );
  }
}
