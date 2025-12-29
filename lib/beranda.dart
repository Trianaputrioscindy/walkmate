import 'dart:async';
import 'dart:developer' as developer;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';
import 'package:pedometer/pedometer.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:myapp/laporan.dart';

class BerandaPage extends StatefulWidget {
  const BerandaPage({super.key});

  @override
  BerandaPageState createState() => BerandaPageState();
}

class BerandaPageState extends State<BerandaPage>
    with AutomaticKeepAliveClientMixin<BerandaPage> {
  // Stream Subscriptions
  StreamSubscription<StepCount>? _stepCountStreamSubscription;
  StreamSubscription<PedestrianStatus>? _pedestrianStatusStreamSubscription;

  // State variables
  int _steps = 0;
  final int _targetSteps = 3000;
  bool _isTracking = false;

  // Simulation
  Timer? _simulationTimer;
  bool _isUsingRealSensor = false;

  // Pedometer
  int _initialPedometerSteps = 0;

  @override
  void initState() {
    super.initState();
    initializeDateFormatting();
    developer.log('BerandaPage: initState called', name: 'myapp.beranda');
  }

  @override
  void dispose() {
    developer.log('BerandaPage: dispose called', name: 'myapp.beranda');
    _stopTracking();
    super.dispose();
  }

  void _toggleTracking() {
    if (_isTracking) {
      _stopTracking();
    } else {
      _startTracking();
    }
  }

  void _startTracking() {
    if (!mounted) return;
    developer.log('BerandaPage: Starting tracking...', name: 'myapp.beranda');

    setState(() {
      _steps = 0;
      _isTracking = true;
      _isUsingRealSensor = false;
      _initialPedometerSteps = 0;
    });

    // Start with simulation immediately.
    _startSimulation();

    // Then, try to initialize the real pedometer.
    _initializePedometer();
  }

  void _stopTracking() {
    developer.log('BerandaPage: Stopping tracking.', name: 'myapp.beranda');
    _simulationTimer?.cancel();
    _stepCountStreamSubscription?.cancel();
    _pedestrianStatusStreamSubscription?.cancel();
    if (mounted) {
      setState(() {
        _isTracking = false;
      });
    }
  }

  void _startSimulation() {
    _simulationTimer?.cancel(); // Ensure no multiple timers are running
    _simulationTimer = Timer.periodic(const Duration(seconds: 3), (timer) {
      if (!mounted || !_isTracking) {
        timer.cancel();
        return;
      }
      // Only increment if we are not using the real sensor.
      if (!_isUsingRealSensor) {
        setState(() {
          _steps++;
        });
      }
    });
  }

  Future<void> _initializePedometer() async {
    developer.log('BerandaPage: Initializing pedometer.',
        name: 'myapp.beranda');
    final status = await Permission.activityRecognition.request();

    if (!mounted) return;

    if (status.isGranted) {
      developer.log('BerandaPage: Pedometer permission granted.',
          name: 'myapp.beranda');
      _stepCountStreamSubscription = Pedometer.stepCountStream.listen(
        _onStepCount,
        onError: _onStepCountError,
      );
      _pedestrianStatusStreamSubscription =
          Pedometer.pedestrianStatusStream.listen(
        (event) => developer.log('Pedestrian Status: ${event.status}',
            name: 'myapp.beranda'),
      );
    } else {
      developer.log(
          'BerandaPage: Pedometer permission denied. Simulation will continue.',
          name: 'myapp.beranda');
      if (status.isPermanentlyDenied) {
        _showPermissionDeniedDialog();
      }
    }
  }

  void _onStepCount(StepCount event) {
    if (!mounted || !_isTracking) return;
    developer.log('Pedometer StepCount event: ${event.steps}',
        name: 'myapp.beranda');

    if (!_isUsingRealSensor) {
      // This is the first valid event from the sensor.
      // Let's switch from simulation to the real sensor.
      developer.log('BerandaPage: Switching from simulation to real sensor.',
          name: 'myapp.beranda');
      _simulationTimer?.cancel(); // Stop simulation
      setState(() {
        _isUsingRealSensor = true;
        _initialPedometerSteps = event.steps;
        _steps = 0; // Reset steps to start counting from 0 with the sensor
      });
      return;
    }

    // Subsequent events: update steps based on the initial value.
    setState(() {
      _steps = event.steps - _initialPedometerSteps;
    });
  }

  void _onStepCountError(error) {
    developer.log(
        'BerandaPage: Pedometer error. Simulation will continue. Error: $error',
        name: 'myapp.beranda',
        level: 900);
    // If the sensor fails, we simply do nothing and let the simulation run.
  }

  void _showPermissionDeniedDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) => AlertDialog(
        title: const Text('Izin Diperlukan'),
        content: const Text(
            'Aplikasi membutuhkan izin pengenalan aktivitas untuk melacak langkah Anda. Tanpa izin, aplikasi akan menggunakan mode simulasi. Anda dapat memberikan izin di pengaturan aplikasi.'),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Tutup'),
          ),
          TextButton(
            onPressed: () {
              openAppSettings();
              Navigator.of(context).pop();
            },
            child: const Text('Buka Pengaturan'),
          ),
        ],
      ),
    );
  }

  // --- Helper methods for UI ---
  int get _getRemainingSteps {
    int remaining = _targetSteps - _steps;
    return remaining > 0 ? remaining : 0;
  }

  double get _getStepProgress {
    double progress = _steps / _targetSteps;
    return progress.clamp(0.0, 1.0);
  }

  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);

    String formattedDate =
        DateFormat('EEEE, dd MMMM yyyy', 'id_ID').format(DateTime.now());

    return Scaffold(
      backgroundColor: const Color(0xFF0096E1),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding:
                const EdgeInsets.symmetric(horizontal: 20.0, vertical: 10.0),
            child: Column(
              children: [
                _buildTopBanner(formattedDate),
                const SizedBox(height: 20),
                _buildCircularProgress(),
                const SizedBox(height: 30),
                _buildStepCounter(),
                // The status text is now removed
                const SizedBox(height: 20),
                _buildReportSection(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // --- UI Widgets ---
  Widget _buildTopBanner(String formattedDate) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
      decoration: BoxDecoration(
        color: const Color(0xFF0096E1),
        borderRadius: BorderRadius.circular(25),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0096E1).withAlpha(102),
            spreadRadius: 2,
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                "Ayo Capai Targetmu!",
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              ),
              ClipOval(
                child: Image.asset(
                  "lib/assets/logo.png",
                  height: 40,
                  width: 40,
                  fit: BoxFit.cover,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            formattedDate,
            style: const TextStyle(color: Colors.white70, fontSize: 14),
          ),
        ],
      ),
    );
  }

  Widget _buildStepCounter() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withAlpha(38),
            spreadRadius: 1,
            blurRadius: 10,
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Target: $_targetSteps',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF0096E1),
                ),
              ),
              const SizedBox(height: 5),
              Text(
                '$_getRemainingSteps langkah lagi',
                style: const TextStyle(color: Colors.black54, fontSize: 14),
              ),
            ],
          ),
          GestureDetector(
            onTap: _toggleTracking,
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color:
                    _isTracking ? Colors.red.shade100 : Colors.green.shade100,
              ),
              child: Icon(
                _isTracking ? Icons.pause : Icons.play_arrow,
                size: 30,
                color: _isTracking ? Colors.red : Colors.green,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCircularProgress() {
    double progress = _getStepProgress;

    return SizedBox(
      width: 250,
      height: 250,
      child: Stack(
        alignment: Alignment.center,
        children: [
          PieChart(
            PieChartData(
              sections: [
                PieChartSectionData(
                  color: _isTracking
                      ? const Color(0xFF0096E1)
                      : Colors.grey.shade400,
                  value: progress * 100,
                  title: '',
                  radius: 25,
                ),
                PieChartSectionData(
                  color: Colors.grey.shade200,
                  value: (1 - progress) * 100,
                  title: '',
                  radius: 25,
                ),
              ],
              centerSpaceRadius: 100,
              sectionsSpace: 0,
              startDegreeOffset: -90,
            ),
          ),
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  _steps.toString(),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 70,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Text(
                  'Langkah',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReportSection() {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
              builder: (context) => LaporanPage(steps: _steps.toString())),
        );
      },
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withAlpha(38),
              spreadRadius: 1,
              blurRadius: 10,
            ),
          ],
        ),
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Icon(Icons.bar_chart, color: Color(0xFF0096E1)),
                SizedBox(width: 15),
                Text(
                  "Laporan Aktivitas",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            Icon(Icons.arrow_forward_ios,
                color: Color(0xFF0096E1), size: 16),
          ],
        ),
      ),
    );
  }
}
