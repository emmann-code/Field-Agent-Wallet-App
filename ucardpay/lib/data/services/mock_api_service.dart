import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_riverpod/legacy.dart';
import '../models/agent_customer_txn_models.dart';

// ─── Offline Simulation ───────────────────────────────────────────────────────

class OfflineSimulationNotifier extends Notifier<bool> {
  @override
  bool build() {
    _loadFromPrefs();
    return false;
  }

  Future<void> _loadFromPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    state = prefs.getBool('offline_simulation') ?? false;
  }

  Future<void> toggle() async {
    state = !state;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('offline_simulation', state);
    if (kDebugMode) {
      debugPrint('[NETWORK] Connectivity: ${state ? "Offline" : "Online"}');
    }
  }
}

final offlineSimulationProvider =
    NotifierProvider<OfflineSimulationNotifier, bool>(
      OfflineSimulationNotifier.new,
    );

// ─── Effective connectivity (real + simulated) ───────────────────────────────

final connectivityProvider = StateProvider<bool>((ref) {
  final simulatedOffline = ref.watch(offlineSimulationProvider);
  if (simulatedOffline) return false;
  return true;
});

// ─── Mock API ─────────────────────────────────────────────────────────────────

class MockApiService {
  final Random _rng = Random();

  Future<Agent> loginAgent(String emailOrId, String password) async {
    await Future.delayed(const Duration(milliseconds: 1200));

    final cleanEmailOrId = emailOrId.trim();
    final cleanPassword = password.trim();

    if (cleanEmailOrId.isEmpty || cleanPassword.isEmpty) {
      throw Exception('Agent ID/Email and Password are required.');
    }

    final isValidUser = cleanEmailOrId == 'agent.id@fieldpay.ng' || cleanEmailOrId == 'FP-AG-00142';
    final isValidPass = cleanPassword == 'password123';

    if (!isValidUser || !isValidPass) {
      throw Exception('Incorrect credentials. Please try again.');
    }

    return Agent(
      id: 'FP-AG-00142',
      name: 'Emeka Okonkwo',
      email: 'agent.id@fieldpay.ng',
      token: 'fpay_tkn_a3f9b82c7d1e',
      tokenExpiry: DateTime.now().add(const Duration(hours: 24)),
    );
  }

  /// Simulates a network call. Returns true on success.
  /// Throws on server error. Returns false on temporary failure.
  Future<bool> syncTransaction(LocalTransaction txn, bool isOffline) async {
    if (isOffline) {
      throw Exception('No network connection — queued locally.');
    }

    final delay = 800 + _rng.nextInt(1400);
    await Future.delayed(Duration(milliseconds: delay));

    final roll = _rng.nextDouble();
    if (roll < 0.20) {
      throw Exception('Server timeout — will retry automatically.');
    }
    if (roll < 0.30) {
      return false; // soft failure — pending again
    }
    return true;
  }
}

final mockApiProvider = Provider<MockApiService>((_) => MockApiService());
