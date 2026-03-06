import 'dart:io';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../l10n/app_localizations.dart';
import '../services/health_service.dart';
import 'bluetooth_scanner_screen.dart';

class ConnectedDevicesScreen extends StatefulWidget {
  const ConnectedDevicesScreen({super.key});

  @override
  State<ConnectedDevicesScreen> createState() => _ConnectedDevicesScreenState();
}

class _ConnectedDevicesScreenState extends State<ConnectedDevicesScreen> {
  static const _accent = Color(0xFF00E5FF); // Cyan accent matching AI Agent

  // Simulated device connection states
  final Map<String, bool> _connectedDevices = {
    'Apple Health': false,
    'Google Fit': false,
    'Fitbit': false,
    'Garmin Connect': false,
    'Smart Watch / Band': false,
  };

  final Map<String, bool> _isConnecting = {
    'Apple Health': false,
    'Google Fit': false,
    'Fitbit': false,
    'Garmin Connect': false,
    'Smart Watch / Band': false,
  };

  // Dynamic subtitles to show fetched data
  final Map<String, String> _deviceSubtitles = {};

  @override
  void initState() {
    super.initState();
    _loadSavedConnections();
  }

  Future<void> _loadSavedConnections() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      for (final device in _connectedDevices.keys) {
        _connectedDevices[device] =
            prefs.getBool('connected_device_$device') ?? false;
      }
    });
  }

  Future<void> _saveConnection(String deviceName, bool isConnected) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('connected_device_$deviceName', isConnected);
  }

  void _toggleConnection(String deviceName) async {
    final currentlyConnected = _connectedDevices[deviceName] ?? false;

    // Disconnecting is instant
    if (currentlyConnected) {
      setState(() {
        _connectedDevices[deviceName] = false;
      });
      _saveConnection(deviceName, false);
      return;
    }

    if (deviceName == 'Smart Watch / Band') {
      final String? connectedWatchName = await Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => const BluetoothScannerScreen()),
      );

      // If they successfully connected to a watch
      if (connectedWatchName != null && mounted) {
        setState(() {
          _connectedDevices[deviceName] = true;
          // Optionally update subtitle/description here to `connectedWatchName`
        });
        _saveConnection(deviceName, true);
      }
      return;
    }

    if (deviceName == 'Apple Health' ||
        deviceName == 'Google Fit' ||
        deviceName == 'Fitbit') {
      if (deviceName == 'Apple Health' && !Platform.isIOS) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context)!.appleHealthOnlyOnIos),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }

      setState(() {
        _isConnecting[deviceName] = true;
      });

      try {
        final authorized = await HealthService.requestPermissions();

        if (mounted) {
          setState(() {
            _isConnecting[deviceName] = false;
            if (authorized) {
              _connectedDevices[deviceName] = true;
            }
          });

          if (authorized) {
            await _saveConnection(deviceName, true);

            // Fetch stats to show as proof
            final stats = await HealthService.fetchDailyStats();

            if (mounted) {
              setState(() {
                _deviceSubtitles[deviceName] =
                    'Synced: ${stats['steps']} Steps, ${stats['calories']} kcal';
              });
            }

            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  AppLocalizations.of(
                    context,
                  )!.successfullyConnected(deviceName),
                ),
                backgroundColor: Colors.green,
              ),
            );
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  AppLocalizations.of(context)!.permissionDenied(deviceName),
                ),
                backgroundColor: Colors.red,
              ),
            );
          }
        }
      } catch (e) {
        if (mounted) {
          setState(() => _isConnecting[deviceName] = false);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(AppLocalizations.of(context)!.errorConnecting),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
      return;
    }

    // Simulated delay for others
    setState(() => _isConnecting[deviceName] = true);
    await Future.delayed(const Duration(seconds: 1));
    if (mounted) {
      setState(() {
        _isConnecting[deviceName] = false;
        _connectedDevices[deviceName] = true;
      });
      await _saveConnection(deviceName, true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D0D0D),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new,
            color: Colors.white,
            size: 20,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          AppLocalizations.of(context)!.connectedDevicesTitle,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              AppLocalizations.of(context)!.connectedDevicesSubtitle,
              style: const TextStyle(
                color: Colors.white54,
                fontSize: 14,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 32),

            Text(
              AppLocalizations.of(context)!.availableIntegrations,
              style: const TextStyle(
                color: Colors.white54,
                fontSize: 12,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.5,
              ),
            ),
            const SizedBox(height: 16),

            _buildDeviceTile(
              name: 'Apple Health',
              description: 'Sync steps, sleep, and heart rate',
              icon: Icons.favorite,
              iconColor: Colors.redAccent,
            ),
            _buildDeviceTile(
              name: 'Google Fit',
              description: 'Sync all supported activity types',
              icon: Icons.directions_run,
              iconColor: Colors.blueAccent,
            ),
            _buildDeviceTile(
              name: 'Fitbit',
              description: 'Sync daily activity and sleep data',
              icon: Icons.watch,
              iconColor: Colors.tealAccent,
            ),
            _buildDeviceTile(
              name: 'Smart Watch / Band',
              description: 'Directly connect via Bluetooth',
              icon: Icons.bluetooth_connected,
              iconColor: Colors.deepPurpleAccent,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDeviceTile({
    required String name,
    required String description,
    required IconData icon,
    required Color iconColor,
  }) {
    final isConnected = _connectedDevices[name] ?? false;
    final isLoading = _isConnecting[name] ?? false;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF131313),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isConnected
              ? _accent.withOpacity(0.3)
              : Colors.white.withOpacity(0.05),
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFF1A1A1A),
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white12),
            ),
            child: Icon(icon, color: iconColor, size: 28),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _deviceSubtitles[name] ?? description,
                  style: const TextStyle(color: Colors.white54, fontSize: 12),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          isLoading
              ? const SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(
                    color: _accent,
                    strokeWidth: 2,
                  ),
                )
              : GestureDetector(
                  onTap: () => _toggleConnection(name),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: isConnected ? Colors.transparent : _accent,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: isConnected
                            ? Colors.red.withOpacity(0.5)
                            : Colors.transparent,
                      ),
                    ),
                    child: Text(
                      isConnected ? 'Disconnect' : 'Connect',
                      style: TextStyle(
                        color: isConnected
                            ? Colors.red.withOpacity(0.8)
                            : Colors.black,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ),
        ],
      ),
    );
  }
}
