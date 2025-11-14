import 'dart:async';
import 'package:internet_connection_checker/internet_connection_checker.dart';
import 'package:connectivity_plus/connectivity_plus.dart';

/// Connectivity service for monitoring network status
/// Provides real-time connectivity information to the app
class ConnectivityService {
  static ConnectivityService? _instance;
  static ConnectivityService get instance {
    _instance ??= ConnectivityService._();
    return _instance!;
  }

  ConnectivityService._() {
    _initializeConnectivity();
    _setupConnectivityListener();
  }

  final StreamController<bool> _connectivityController = StreamController<bool>.broadcast();
  final InternetConnectionChecker _connectionChecker = InternetConnectionChecker();

  ConnectivityResult _currentConnectivity = ConnectivityResult.none;
  bool _isOnline = false;
  Timer? _periodicCheck;

  /// Stream of connectivity status changes
  Stream<bool> get connectivityStream => _connectivityController.stream;

  /// Current connectivity status
  bool get isOnline => _isOnline;

  /// Current connectivity type
  ConnectivityResult get currentConnectivity => _currentConnectivity;

  /// Check if device has any connection (doesn't guarantee internet)
  bool get hasConnection => _currentConnectivity != ConnectivityResult.none;

  /// Check if device is connected to WiFi
  bool get isWifi => _currentConnectivity == ConnectivityResult.wifi;

  /// Check if device is connected to mobile network
  bool get isMobile => _currentConnectivity == ConnectivityResult.mobile;

  /// Check if device is connected to ethernet
  bool get isEthernet => _currentConnectivity == ConnectivityResult.ethernet;

  /// Initialize connectivity status
  Future<void> _initializeConnectivity() async {
    try {
      _currentConnectivity = await Connectivity().checkConnectivity();
      _isOnline = await _connectionChecker.hasConnection;

      _connectivityController.add(_isOnline);
      print('Initial connectivity: $_currentConnectivity, Online: $_isOnline');
    } catch (e) {
      print('Error initializing connectivity: $e');
      _currentConnectivity = ConnectivityResult.none;
      _isOnline = false;
      _connectivityController.add(_isOnline);
    }
  }

  /// Setup connectivity change listener
  void _setupConnectivityListener() {
    // Listen for connectivity changes
    Connectivity().onConnectivityChanged.listen((ConnectivityResult result) async {
      _currentConnectivity = result;
      await _checkInternetConnection();
    });

    // Start periodic internet connection checks
    _startPeriodicCheck();
  }

  /// Start periodic internet connection checks
  void _startPeriodicCheck() {
    _periodicCheck = Timer.periodic(
      const Duration(seconds: 30),
      (_) => _checkInternetConnection(),
    );
  }

  /// Check actual internet connection
  Future<void> _checkInternetConnection() async {
    try {
      final wasOnline = _isOnline;
      _isOnline = await _connectionChecker.hasConnection;

      // Notify listeners if status changed
      if (wasOnline != _isOnline) {
        _connectivityController.add(_isOnline);
        print('Connectivity changed: Online: $_isOnline, Type: $_currentConnectivity');
      }
    } catch (e) {
      print('Error checking internet connection: $e');
      if (_isOnline) {
        _isOnline = false;
        _connectivityController.add(_isOnline);
      }
    }
  }

  /// Manual connectivity check
  Future<bool> checkConnectivity() async {
    try {
      _currentConnectivity = await Connectivity().checkConnectivity();
      await _checkInternetConnection();
      return _isOnline;
    } catch (e) {
      print('Error checking connectivity: $e');
      return false;
    }
  }

  /// Wait for connectivity to be available
  Future<bool> waitForConnectivity({
    Duration timeout = const Duration(seconds: 30),
  }) async {
    if (_isOnline) return true;

    final completer = Completer<bool>();
    late StreamSubscription subscription;

    subscription = connectivityStream.listen((isConnected) {
      if (isConnected) {
        subscription.cancel();
        if (!completer.isCompleted) {
          completer.complete(true);
        }
      }
    });

    // Timeout handling
    Timer(timeout, () {
      if (!completer.isCompleted) {
        subscription.cancel();
        completer.complete(false);
      }
    });

    return completer.future;
  }

  /// Get connection type as string
  String getConnectionTypeString() {
    switch (_currentConnectivity) {
      case ConnectivityResult.wifi:
        return 'WiFi';
      case ConnectivityResult.mobile:
        return 'Mobile';
      case ConnectivityResult.ethernet:
        return 'Ethernet';
      case ConnectivityResult.bluetooth:
        return 'Bluetooth';
      case ConnectivityResult.none:
        return 'None';
      default:
        return 'Unknown';
    }
  }

  /// Check if current connection is suitable for large uploads
  bool isSuitableForLargeUploads() {
    return _isOnline && (_currentConnectivity == ConnectivityResult.wifi || _currentConnectivity == ConnectivityResult.ethernet);
  }

  /// Check if current connection is suitable for critical operations
  bool isSuitableForCriticalOperations() {
    return _isOnline && _currentConnectivity != ConnectivityResult.bluetooth;
  }

  /// Get connection strength information (WiFi only)
  Future<ConnectionStrength> getConnectionStrength() async {
    // Note: This would require platform-specific implementation
    // For now, return estimated strength based on connectivity type
    if (!_isOnline) return ConnectionStrength.none;

    switch (_currentConnectivity) {
      case ConnectivityResult.wifi:
        return ConnectionStrength.excellent;
      case ConnectivityResult.ethernet:
        return ConnectionStrength.excellent;
      case ConnectivityResult.mobile:
        return ConnectionStrength.good;
      case ConnectivityResult.bluetooth:
        return ConnectionStrength.poor;
      case ConnectivityResult.none:
        return ConnectionStrength.none;
      default:
        return ConnectionStrength.unknown;
    }
  }

  /// Add custom connectivity listener
  StreamSubscription addListener(void Function(bool isOnline) listener) {
    return connectivityStream.listen(listener);
  }

  /// Dispose of the service
  void dispose() {
    _periodicCheck?.cancel();
    _connectivityController.close();
  }
}

/// Connection strength enumeration
enum ConnectionStrength {
  none,
  poor,
  fair,
  good,
  excellent,
  unknown,
}

/// Connectivity utility methods
class ConnectivityUtils {
  ConnectivityUtils._();

  /// Check if connectivity result represents a network connection
  static bool hasNetworkConnection(ConnectivityResult result) {
    return result != ConnectivityResult.none && result != ConnectivityResult.bluetooth;
  }

  /// Get human-readable connectivity status
  static String getConnectivityStatusString(bool isOnline, ConnectivityResult connectivity) {
    if (!isOnline) return 'No Internet';

    switch (connectivity) {
      case ConnectivityResult.wifi:
        return 'WiFi Connected';
      case ConnectivityResult.mobile:
        return 'Mobile Connected';
      case ConnectivityResult.ethernet:
        return 'Ethernet Connected';
      case ConnectivityResult.bluetooth:
        return 'Bluetooth Connected (No Internet)';
      case ConnectivityResult.none:
        return 'No Connection';
      default:
        return 'Unknown Connection';
    }
  }

  /// Get color for connectivity status (for UI)
  static int getConnectivityColor(bool isOnline, ConnectivityResult connectivity) {
    if (!isOnline) return 0xFFFF5252; // Red for no internet

    switch (connectivity) {
      case ConnectivityResult.wifi:
      case ConnectivityResult.ethernet:
        return 0xFF4CAF50; // Green for good connection
      case ConnectivityResult.mobile:
        return 0xFFFF9800; // Orange for mobile
      default:
        return 0xFFFF5252; // Red for unknown/none
    }
  }
}

/// Extension methods for connectivity
extension ConnectivityExtensions on bool {
  /// Convert boolean to connection status
  ConnectionStrength toConnectionStrength() {
    if (this) return ConnectionStrength.good;
    return ConnectionStrength.none;
  }
}

/// Connectivity listener widget mixin
mixin ConnectivityListenerMixin {
  StreamSubscription<bool>? _connectivitySubscription;

  void startConnectivityListener(void Function(bool isOnline) onConnectivityChanged) {
    _connectivitySubscription = ConnectivityService.instance.addListener(onConnectivityChanged);
  }

  void stopConnectivityListener() {
    _connectivitySubscription?.cancel();
    _connectivitySubscription = null;
  }
}