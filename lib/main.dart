import 'dart:async';
import 'dart:io';
import 'dart:convert';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:geolocator/geolocator.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Food Express',
      theme: ThemeData(primarySwatch: Colors.red),
      home: const LoginScreen(),
    );
  }
}

// ЭКРАН ВХОДА
class LoginScreen extends StatefulWidget {
  const LoginScreen({Key? key}) : super(key: key);
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  int _roleMode = 0; // 0-Курьер, 1-Директор, 2-Владелец

  void _login() {
    if (_roleMode == 0) {
      if (_phoneController.text.isNotEmpty) {
        Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const MainScreen()));
      } else {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Введите номер!')));
      }
    } else if (_roleMode == 1) {
      if (_passwordController.text == 'dir777') {
        Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const DirectorScreen()));
      } else {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Неверный пароль!')));
      }
    } else {
      if (_passwordController.text == 'boss123') {
        Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const OwnerScreen()));
      } else {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Неверный пароль!')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              const Icon(Icons.fastfood, size: 80, color: Color(0xFFE53935)),
              const SizedBox(height: 20),
              const Text('FOOD EXPRESS', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Color(0xFFE53935))),
              const SizedBox(height: 30),
              DropdownButton<int>(
                value: _roleMode,
                isExpanded: true,
                items: const [
                  DropdownMenuItem(value: 0, child: Text('Я КУРЬЕР')),
                  DropdownMenuItem(value: 1, child: Text('Я ДИРЕКТОР')),
                  DropdownMenuItem(value: 2, child: Text('Я ВЛАДЕЛЕЦ')),
                ],
                onChanged: (val) => setState(() => _roleMode = val!),
              ),
              const SizedBox(height: 20),
              if (_roleMode == 0) ...[
                TextField(
                  controller: _phoneController,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(labelText: 'Номер телефона', border: OutlineInputBorder()),
                ),
              ] else ...[
                TextField(
                  controller: _passwordController,
                  obscureText: true,
                  decoration: InputDecoration(
                    labelText: _roleMode == 1 ? 'Пароль директора (dir777)' : 'Пароль владельца (boss123)',
                    border: const OutlineInputBorder(),
                  ),
                ),
              ],
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFE53935), foregroundColor: Colors.white),
                  onPressed: _login,
                  child: const Text('ВОЙТИ'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ЭКРАН ДИРЕКТОРА
class DirectorScreen extends StatelessWidget {
  const DirectorScreen({Key? key}) : super(key: key);
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Панель Директора'), backgroundColor: Colors.blueGrey),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text('Выгодность точек:', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          Card(color: Colors.red[50], child: const ListTile(title: Text('Торгмастер'), subtitle: Text('2 обмена. НИЗКАЯ'), trailing: Icon(Icons.warning, color: Colors.red))),
          Card(color: Colors.green[50], child: const ListTile(title: Text('ТЦ Мега'), subtitle: Text('0 обменов. ВЫСОКАЯ'), trailing: Icon(Icons.check_circle, color: Colors.green))),
        ],
      ),
    );
  }
}

// ЭКРАН ВЛАДЕЛЬЦА (ТЕБЯ)
class OwnerScreen extends StatefulWidget {
  const OwnerScreen({Key? key}) : super(key: key);
  @override
  State<OwnerScreen> createState() => _OwnerScreenState();
}

class _OwnerScreenState extends State<OwnerScreen> {
  List<Map<String, String>> _pendingCouriers = [{'name': 'Иван', 'phone': '+7 999 123-45-67'}];
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Панель Владельца'), backgroundColor: Colors.black87),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text('Запросы курьеров:', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          ..._pendingCouriers.map((courier) => Card(
            color: Colors.amber[100],
            child: ListTile(
              leading: const Icon(Icons.person),
              title: Text('${courier['name']} (${courier['phone']})'),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(icon: const Icon(Icons.check, color: Colors.green), onPressed: () => setState(() => _pendingCouriers.remove(courier))),
                  IconButton(icon: const Icon(Icons.close, color: Colors.red), onPressed: () => setState(() => _pendingCouriers.remove(courier))),
                ],
              ),
            ),
          )).toList(),
        ],
      ),
    );
  }
}

// ОСНОВНОЙ ЭКРАН КУРЬЕРА
class MainScreen extends StatefulWidget {
  const MainScreen({Key? key}) : super(key: key);
  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  bool _isLoading = false;
  String _resultText = 'Выберите Excel-файл';
  double _totalDistanceKm = 0.0;
  String _distanceToNextTurn = '';
  IconData _turnIcon = Icons.straight;
  double _currentSpeed = 0.0;
  String _timeToTarget = '';
  bool _isMenuHidden = false;
  List<LatLng> _routePoints = []; 
  List<LatLng> _allMarkers = []; 
  int _currentTargetIndex = 0; 
  List<Map<String, dynamic>> _pointsInfo = [];
  LatLng? _currentPosition;
  double _heading = 0.0; 
  bool _isRecalculating = false;
  bool _isPickingOnMap = false;
  
  final MapController _mapController = MapController();
  StreamSubscription<Position>? _positionStreamSubscription;
  static const platform = MethodChannel('com.example.food_express_route/file');
  
  final String _mapboxToken = 'pk.eyJ1IjoicmFpbDc3NyIsImEiOiJjbXc0eTdvY3owMmwxMnlxd3NqdDNqYXFhIn0.QSlooIUtFVn94FW-odWkZQ';
  final String _ufaCenter = '55.9721,54.7388';

  // НАСТРОЙКИ РЕНТАБЕЛЬНОСТИ
  final double _costPerKm = 10.0; 
  final double _profitPerSandwich = 50.0; 

  @override
  void initState() {
    super.initState();
    _startLocationTracking();
  }

  @override
  void dispose() {
    _positionStreamSubscription?.cancel();
    super.dispose();
  }

  Future<void> _startLocationTracking() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) return;
    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) permission = await Geolocator.requestPermission();
    if (permission == LocationPermission.denied || permission == LocationPermission.deniedForever) return;
    try {
      final pos = await Geolocator.getCurrentPosition(desiredAccuracy: LocationAccuracy.high, timeLimit: const Duration(seconds: 5));
      if (mounted) {
        setState(() { _currentPosition = LatLng(pos.latitude, pos.longitude); _resultText = 'Готов к работе!'; });
        _mapController.move(_currentPosition!, 16.0);
      }
    } catch (e) {}
    _positionStreamSubscription = Geolocator.getPositionStream(
      locationSettings: const LocationSettings(accuracy: LocationAccuracy.high, distanceFilter: 2),
    ).listen((Position position) {
      if (mounted) {
        setState(() {
          _currentPosition = LatLng(position.latitude, position.longitude);
          _currentSpeed = position.speed * 3.6;
          if (position.heading >= 0 && position.heading <= 360) _heading = position.heading;
        });
        _checkArrival();
        _checkOffRoute();
        _updateTurnHint();
        if (_currentPosition != null) {
          _mapController.move(_currentPosition!, _mapController.camera.zoom);
          _mapController.rotate(-_heading);
        }
      }
    });
  }

  void _checkProfitability(LatLng targetPoint, int sandwichCount) {
    if (_currentPosition == null) return;
    final distanceMeters = Geolocator.distanceBetween(_currentPosition!.latitude, _currentPosition!.longitude, targetPoint.latitude, targetPoint.longitude);
    final distanceKm = distanceMeters / 1000;
    final travelCost = distanceKm * _costPerKm;
    final potentialProfit = sandwichCount * _profitPerSandwich;

    if (travelCost > potentialProfit && sandwichCount > 0) {
      setState(() { _resultText = '⚠️ ВНИМАНИЕ: Ехать невыгодно!'; });
    } else {
      setState(() { _resultText = 'Едем к точке ${_currentTargetIndex + 1}'; });
    }
  }

  void _updateTurnHint() {
    if (_currentPosition == null || _routePoints.isEmpty || _currentTargetIndex >= _allMarkers.length) return;
    for (int i = 0; i < _routePoints.length; i++) {
      final dist = Geolocator.distanceBetween(_currentPosition!.latitude, _currentPosition!.longitude, _routePoints[i].latitude, _routePoints[i].longitude);
      if (dist > 20) {
        final bearingToPoint = Geolocator.bearingBetween(_currentPosition!.latitude, _currentPosition!.longitude, _routePoints[i].latitude, _routePoints[i].longitude);
        double angleDiff = (bearingToPoint - _heading).abs();
        if (angleDiff > 180) angleDiff = 360 - angleDiff;
        setState(() {
          if (dist > 50) {
            _distanceToNextTurn = 'Через ${dist.toInt()} м';
            if (angleDiff < 30) _turnIcon = Icons.straight;
            else if (bearingToPoint > _heading) _turnIcon = Icons.turn_right;
            else _turnIcon = Icons.turn_left;
          } else _distanceToNextTurn = '';
        });
        break;
      }
    }
  }

  void _checkOffRoute() {
    if (_routePoints.isEmpty || _currentPosition == null || _isRecalculating || _currentTargetIndex >= _allMarkers.length) return;
    double minDistance = double.infinity;
    for (var point in _routePoints) {
      final distance = Geolocator.distanceBetween(_currentPosition!.latitude, _currentPosition!.longitude, point.latitude, point.longitude);
      if (distance < minDistance) minDistance = distance;
    }
    if (minDistance > 50) _recalculateRoute();
  }

  Future<void> _recalculateRoute() async {
    if (_currentTargetIndex >= _allMarkers.length || _currentPosition == null) return;
    setState(() { _isRecalculating = true; _resultText = 'Перестраиваем...'; });
    await _updateRouteForCurrentTarget();
    setState(() { _isRecalculating = false; });
  }

  void _checkArrival() {
    if (_currentPosition == null || _allMarkers.isEmpty || _currentTargetIndex >= _allMarkers.length) return;
    final distance = Geolocator.distanceBetween(_currentPosition!.latitude, _currentPosition!.longitude, _allMarkers[_currentTargetIndex].latitude, _allMarkers[_currentTargetIndex].longitude);
    if (distance < 50) _completeCurrentPoint();
  }

  void _completeCurrentPoint() {
    if (_currentTargetIndex < _allMarkers.length - 1) {
      setState(() { _currentTargetIndex++; _updateRouteForCurrentTarget(); });
    } else {
      setState(() { _resultText = 'Маршрут завершен.'; _allMarkers.clear(); _routePoints.clear(); _distanceToNextTurn = ''; _timeToTarget = ''; });
    }
  }

  Future<void> _updateRouteForCurrentTarget() async {
    if (_currentPosition == null || _allMarkers.isEmpty || _currentTargetIndex >= _allMarkers.length) return;
    final target = _allMarkers[_currentTargetIndex];
    final start = _currentPosition!;
    setState(() { _resultText = 'Строим маршрут...'; _distanceToNextTurn = ''; });
    
    Map<String, dynamic> currentInfo = _currentTargetIndex < _pointsInfo.length ? _pointsInfo[_currentTargetIndex] : {'isExchange': false, 'count': 0};
    _checkProfitability(target, currentInfo['count']);

    final url = 'https://api.mapbox.com/directions/v5/mapbox/driving/${start.longitude},${start.latitude};${target.longitude},${target.latitude}?geometries=geojson&access_token=$_mapboxToken';
    try {
      final response = await http.get(Uri.parse(url));
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['routes'] != null && data['routes'].isNotEmpty) {
          final route = data['routes'][0];
          final geometry = route['geometry']['coordinates'] as List;
          List<LatLng> roadPoints = geometry.map((c) => LatLng(c[1], c[0])).toList();
          _totalDistanceKm += route['distance'] / 1000;
          setState(() { _routePoints = roadPoints; _timeToTarget = '${(route['duration'] / 60).round()} мин'; });
          _mapController.fitCamera(CameraFit.bounds(bounds: LatLngBounds.fromPoints([start, target]), padding: const EdgeInsets.all(50)));
          return;
        }
      }
    } catch (e) {}
    setState(() { _resultText = 'Нет связи.'; });
  }

  Future<void> _pickAndUploadFile() async {
    if (_currentPosition == null) return;
    try {
      final String? filePath = await platform.invokeMethod('pickFile');
      if (filePath == null) return;
      setState(() { _isLoading = true; _resultText = 'Построение...'; });
      File file = File(filePath);
      var uri = Uri.parse('http://95.163.230.180:8081/upload');
      var request = http.MultipartRequest('POST', uri);
      request.files.add(await http.MultipartFile.fromPath('file', file.path));
      var streamedResponse = await request.send();
      var response = await http.Response.fromStream(streamedResponse);
      if (response.statusCode == 200) {
        var data = jsonDecode(response.body);
        List<LatLng> markerPoints = [];
        List<Map<String, dynamic>> pointsData = [];
        if (data['points'] != null) {
          for (var p in data['points']) {
            var parts = p.split(',');
            if (parts.length >= 2) {
              markerPoints.add(LatLng(double.parse(parts[1]), double.parse(parts[0])));
              pointsData.add({'isExchange': parts.length > 2 ? (parts[2] == 'true') : false, 'count': parts.length > 3 ? int.parse(parts[3]) : 0});
            }
          }
        }
        setState(() { _isLoading = false; _allMarkers = markerPoints; _pointsInfo = pointsData; _currentTargetIndex = 0; });
        if (markerPoints.isNotEmpty) await _updateRouteForCurrentTarget();
      } else {
        setState(() { _isLoading = false; _resultText = 'Ошибка сервера.'; });
      }
    } catch (e) {
      setState(() { _isLoading = false; _resultText = 'Ошибка: $e'; });
    }
  }

  Future<void> _addPointManually() async {
    final TextEditingController controller = TextEditingController();
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Добавить точку'),
          content: TextField(controller: controller, decoration: const InputDecoration(hintText: 'Например: ул. Ленина 5')),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Отмена')),
            TextButton(onPressed: () async {
              final address = controller.text;
              if (address.isNotEmpty) { Navigator.pop(context); await _geocodeAndAddPoint(address); }
            }, child: const Text('Найти')),
          ],
        );
      },
    );
  }

  Future<void> _geocodeAndAddPoint(String address) async {
    setState(() { _isLoading = true; _resultText = 'Ищем адрес...'; });
    String proximity = _ufaCenter; 
    if (_currentPosition != null) proximity = '${_currentPosition!.longitude},${_currentPosition!.latitude}';
    final url = 'https://api.mapbox.com/geocoding/v5/mapbox.places/${Uri.encodeComponent(address)}.json?access_token=$_mapboxToken&limit=1&proximity=$proximity';
    try {
      final response = await http.get(Uri.parse(url));
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['features'] != null && data['features'].isNotEmpty) {
          final coords = data['features'][0]['geometry']['coordinates'];
          final newPoint = LatLng(coords[1], coords[0]);
          setState(() { _allMarkers.add(newPoint); _pointsInfo.add({'isExchange': false, 'count': 0}); _isLoading = false; _resultText = 'Точка добавлена!'; });
          _mapController.move(newPoint, 16.0);
        } else {
          setState(() { _isLoading = false; _resultText = 'Адрес не найден.'; });
        }
      }
    } catch (e) { setState(() { _isLoading = false; _resultText = 'Ошибка поиска.'; }); }
  }

  void _enablePickOnMap() => setState(() { _isPickingOnMap = true; _resultText = 'Ткните в карту'; });

  void _handleMapTap(TapPosition tapPosition, LatLng point) {
    if (!_isPickingOnMap) return;
    setState(() { _isPickingOnMap = false; });
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Добавить точку?'),
          content: Text('Координаты: ${point.latitude.toStringAsFixed(4)}, ${point.longitude.toStringAsFixed(4)}'),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Отмена')),
            TextButton(onPressed: () {
              setState(() { _allMarkers.add(point); _pointsInfo.add({'isExchange': false, 'count': 0}); _resultText = 'Добавлено!'; });
              Navigator.pop(context);
            }, child: const Text('Добавить')),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    List<LatLng> visibleMarkers = _allMarkers.sublist(_currentTargetIndex);
    Map<String, dynamic> currentInfo = _currentTargetIndex < _pointsInfo.length ? _pointsInfo[_currentTargetIndex] : {'isExchange': false, 'count': 0};
    
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFFE53935),
        toolbarHeight: 70,
        title: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('${_currentSpeed.toStringAsFixed(0)} км/ч', style: const TextStyle(fontSize: 16, color: Colors.white)),
            Text(_timeToTarget.isNotEmpty ? _timeToTarget : '--', style: const TextStyle(fontSize: 24, color: Colors.white)),
          ],
        ),
        actions: [
          if (_allMarkers.isNotEmpty)
            Padding(padding: const EdgeInsets.only(right: 10), child: ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: Colors.green), onPressed: _completeCurrentPoint, child: const Text('Я НА МЕСТЕ'))),
        ],
      ),
      body: Stack(
        children: [
          Positioned.fill(
            child: FlutterMap(
              mapController: _mapController,
              options: MapOptions(initialCenter: _currentPosition ?? const LatLng(54.7388, 55.9721), initialZoom: 16.0, onTap: _handleMapTap),
              children: [
                TileLayer(urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png', userAgentPackageName: 'com.example.food_express_route'),
                PolylineLayer(polylines: [Polyline(points: _routePoints, strokeWidth: 6.0, color: Colors.blue)]),
                MarkerLayer(
                  markers: visibleMarkers.asMap().entries.map((entry) {
                    int originalIndex = entry.key + _currentTargetIndex;
                    bool isEx = originalIndex < _pointsInfo.length && _pointsInfo[originalIndex]['isExchange'];
                    return Marker(point: entry.value, width: 30, height: 30, child: Container(decoration: BoxDecoration(color: isEx ? Colors.orange : Colors.red, shape: BoxShape.circle), child: Center(child: Text('${originalIndex + 1}', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)))));
                  }).toList(),
                ),
              ],
            ),
          ),
          if (_allMarkers.isNotEmpty && _currentTargetIndex < _allMarkers.length)
            Positioned(
              top: 10, left: 10, right: 10,
              child: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(color: currentInfo['isExchange'] ? Colors.orange : Colors.green, borderRadius: BorderRadius.circular(10)),
                child: Column(
                  children: [
                    Text('Точка ${_currentTargetIndex + 1}', style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                    if (currentInfo['count'] > 0) Text('Везем: ${currentInfo['count']} шт.', style: const TextStyle(color: Colors.white, fontSize: 16)),
                    if (currentInfo['isExchange']) const Text('ОБМЕН', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
            ),
          AnimatedPositioned(
            duration: const Duration(milliseconds: 300),
            bottom: _isMenuHidden ? -220 : 0,
            left: 0, right: 0,
            child: Container(
              height: 220,
              decoration: const BoxDecoration(color: Colors.white, borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
              child: Column(
                children: [
                  GestureDetector(onTap: () => setState(() => _isMenuHidden = !_isMenuHidden), child: Container(margin: const EdgeInsets.all(10), width: 50, height: 5, decoration: BoxDecoration(color: Colors.grey[400], borderRadius: BorderRadius.circular(10)))),
                  Text(_resultText),
                  const SizedBox(height: 10),
                  ElevatedButton(onPressed: _isLoading ? null : _pickAndUploadFile, child: const Text('ВЫБРАТЬ EXCEL')),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      ElevatedButton(onPressed: _isLoading ? null : _addPointManually, style: ElevatedButton.styleFrom(backgroundColor: Colors.blue), child: const Text('+ ТЕКСТОМ', style: TextStyle(color: Colors.white, fontSize: 12))),
                      ElevatedButton(onPressed: _isLoading ? null : _enablePickOnMap, style: ElevatedButton.styleFrom(backgroundColor: _isPickingOnMap ? Colors.orange : Colors.blue), child: Text(_isPickingOnMap ? 'ТКНИТЕ...' : 'КАРТА', style: const TextStyle(color: Colors.white, fontSize: 12))),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
