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
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text('${_currentSpeed.toStringAsFixed(0)}', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white)),
                const Text('км/ч', style: TextStyle(fontSize: 10, color: Colors.white70)),
              ],
            ),
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.traffic, color: _timeToTarget.isNotEmpty ? Colors.orange : Colors.white70, size: 24),
                Text(_timeToTarget.isNotEmpty ? 'Пробки есть' : 'Свободно', style: const TextStyle(fontSize: 10, color: Colors.white70)),
              ],
            ),
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(_timeToTarget.isNotEmpty ? _timeToTarget : '--', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white)),
                const Text('в пути', style: TextStyle(fontSize: 10, color: Colors.white70)),
              ],
            ),
          ],
        ),
        actions: [
          if (_allMarkers.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(right: 10),
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: Colors.green, foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(horizontal: 10), minimumSize: const Size(0, 36)),
                onPressed: _completeCurrentPoint,
                child: const Text('Я НА МЕСТЕ', style: TextStyle(fontSize: 12)),
              ),
            ),
        ],
      ),
      body: Stack(
        children: [
          Positioned.fill(
            child: FlutterMap(
              mapController: _mapController,
              options: MapOptions(
                initialCenter: _currentPosition ?? const LatLng(54.7388, 55.9721),
                initialZoom: 16.0,
                onTap: _handleMapTap,
                interactionOptions: const InteractionOptions(flags: InteractiveFlag.pinchZoom | InteractiveFlag.drag | InteractiveFlag.rotate),
              ),
              children: [
                TileLayer(urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png', userAgentPackageName: 'com.example.food_express_route'),
                TileLayer(urlTemplate: 'https://api.mapbox.com/styles/v1/mapbox/traffic-day-v2/tiles/{z}/{x}/{y}?access_token=$_mapboxToken', userAgentPackageName: 'com.example.food_express_route', opacity: 0.4),
                PolylineLayer(polylines: [Polyline(points: _routePoints, strokeWidth: 6.0, color: Colors.blue)]),
                MarkerLayer(
                  markers: visibleMarkers.asMap().entries.map((entry) {
                    int originalIndex = entry.key + _currentTargetIndex;
                    LatLng point = entry.value;
                    bool markerIsExchange = originalIndex < _pointsInfo.length && _pointsInfo[originalIndex]['isExchange'];
                    return Marker(
                      point: point, width: 30, height: 30,
                      child: Container(
                        decoration: BoxDecoration(color: markerIsExchange ? Colors.orange : Colors.red, shape: BoxShape.circle),
                        child: Center(child: Text('${originalIndex + 1}', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14))),
                      ),
                    );
                  }).toList(),
                ),
                if (_currentPosition != null)
                  MarkerLayer(
                    markers: [
                      Marker(
                        point: _currentPosition!, width: 24, height: 24,
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.blue, shape: BoxShape.circle, border: Border.all(color: Colors.white, width: 3),
                            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.3), blurRadius: 5)],
                          ),
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ),
          if (_distanceToNextTurn.isNotEmpty)
            Positioned(
              top: 10, left: 10, right: 10,
              child: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(color: Colors.blue, borderRadius: BorderRadius.circular(10)),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(_turnIcon, color: Colors.white, size: 40),
                    const SizedBox(width: 10),
                    Text(_distanceToNextTurn, style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
            ),
          if (_allMarkers.isNotEmpty && _currentTargetIndex < _allMarkers.length)
            Positioned(
              top: _distanceToNextTurn.isNotEmpty ? 80 : 10, left: 10, right: 10,
              child: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(color: currentInfo['isExchange'] ? Colors.orange : Colors.green, borderRadius: BorderRadius.circular(10)),
                child: Column(
                  children: [
                    Text('Точка ${_currentTargetIndex + 1}', style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                    if (currentInfo['count'] > 0) Text('Везем: ${currentInfo['count']} шт.', style: const TextStyle(color: Colors.white, fontSize: 16)),
                    if (currentInfo['isExchange']) const Text('⚠️ ОБМЕННЫЙ СЭНДВИЧ', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
            ),
          Positioned(
            right: 10, bottom: 200,
            child: Column(
              children: [
                FloatingActionButton(mini: true, backgroundColor: Colors.white, child: const Icon(Icons.add, color: Colors.black), onPressed: () { _mapController.move(_mapController.camera.center, _mapController.camera.zoom + 1); }),
                const SizedBox(height: 10),
                FloatingActionButton(mini: true, backgroundColor: Colors.white, child: const Icon(Icons.remove, color: Colors.black), onPressed: () { _mapController.move(_mapController.camera.center, _mapController.camera.zoom - 1); }),
              ],
            ),
          ),
          AnimatedPositioned(
            duration: const Duration(milliseconds: 300),
            bottom: _isMenuHidden ? -350 : 0,
            left: 0, right: 0,
            child: Container(
              height: 300,
              decoration: const BoxDecoration(color: Colors.white, borderRadius: BorderRadius.vertical(top: Radius.circular(20)), boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 10, spreadRadius: 2)]),
              child: Column(
                children: [
                  GestureDetector(
                    onTap: () { setState(() { _isMenuHidden = !_isMenuHidden; }); },
                    child: Container(margin: const EdgeInsets.only(top: 10, bottom: 10), width: 50, height: 5, decoration: BoxDecoration(color: Colors.grey[400], borderRadius: BorderRadius.circular(10))),
                  ),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(_resultText, style: const TextStyle(fontSize: 14)),
                              Text('Всего: ${_totalDistanceKm.toStringAsFixed(1)} км', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.grey)),
                            ],
                          ),
                          const SizedBox(height: 10),
                          SizedBox(width: double.infinity, child: ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFE53935), foregroundColor: Colors.white, minimumSize: const Size(0, 50)), onPressed: _isLoading ? null : _pickAndUploadFile, child: const Text('ВЫБРАТЬ EXCEL', style: TextStyle(fontSize: 14)))),
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              Expanded(child: ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: Colors.blue, foregroundColor: Colors.white, minimumSize: const Size(0, 50)), onPressed: _isLoading ? null : _addPointManually, child: const Text('+ ТЕКСТОМ', style: TextStyle(fontSize: 12)))),
                              const SizedBox(width: 10),
                              Expanded(child: ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: _isPickingOnMap ? Colors.orange : Colors.blue, foregroundColor: Colors.white, minimumSize: const Size(0, 50)), onPressed: _isLoading ? null : _enablePickOnMap, child: Text(_isPickingOnMap ? 'ТКНИТЕ...' : 'УКАЗАТЬ НА КАРТЕ', style: const TextStyle(fontSize: 12)))),
                            ],
                          ),
                          const SizedBox(height: 10),
                          if (_allMarkers.isNotEmpty)
                            SizedBox(width: double.infinity, child: ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: Colors.purple, foregroundColor: Colors.white, minimumSize: const Size(0, 50)), onPressed: _openReorderScreen, child: const Text('СПИСОК ТОЧЕК (СОРТИРОВКА)', style: TextStyle(fontSize: 14)))),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          AnimatedPositioned(
            duration: const Duration(milliseconds: 300),
            right: 10, bottom: _isMenuHidden ? 20 : 320,
            child: FloatingActionButton(
              backgroundColor: Colors.blue, child: const Icon(Icons.my_location, color: Colors.white),
              onPressed: () { if (_currentPosition != null) { _mapController.move(_currentPosition!, 16.0); } else { _startLocationTracking(); } },
            ),
          ),
        ],
      ),
    );
  }
}

class ReorderPointsScreen extends StatefulWidget {
  final List<LatLng> markers;
  final Function(List<LatLng>) onSave;
  const ReorderPointsScreen({Key? key, required this.markers, required this.onSave}) : super(key: key);
  @override
  State<ReorderPointsScreen> createState() => _ReorderPointsScreenState();
}

class _ReorderPointsScreenState extends State<ReorderPointsScreen> {
  late List<LatLng> _tempMarkers;
  List<String> _addresses = [];
  final String _mapboxToken = 'pk.eyJ1IjoicmFpbDc3NyIsImEiOiJjbXc0eTdvY3owMmwxMnlxd3NqdDNqYXFhIn0.QSlooIUtFVn94FW-odWkZQ';

  @override
  void initState() {
    super.initState();
    _tempMarkers = List.from(widget.markers);
    _addresses = List.filled(_tempMarkers.length, 'Загрузка адреса...');
    _fetchAddresses();
  }

  Future<void> _fetchAddresses() async {
    for (int i = 0; i < _tempMarkers.length; i++) {
      final point = _tempMarkers[i];
      final url = 'https://api.mapbox.com/geocoding/v5/mapbox.places/${point.longitude},${point.latitude}.json?access_token=$_mapboxToken&limit=1';
      try {
        final response = await http.get(Uri.parse(url));
        if (response.statusCode == 200) {
          final data = jsonDecode(response.body);
          if (data['features'] != null && data['features'].isNotEmpty) {
            String address = data['features'][0]['place_name'] ?? 'Адрес не найден';
            if (address.contains(',')) {
              List<String> parts = address.split(',');
              if (parts.length >= 2) address = '${parts[0]}, ${parts[1]}';
            }
            if (mounted) setState(() { _addresses[i] = address; });
          }
        }
      } catch (e) {}
    }
  }

  void _moveUp(int index) {
    if (index > 0) {
      setState(() {
        final item = _tempMarkers.removeAt(index);
        final addr = _addresses.removeAt(index);
        _tempMarkers.insert(index - 1, item);
        _addresses.insert(index - 1, addr);
      });
    }
  }

  void _moveDown(int index) {
    if (index < _tempMarkers.length - 1) {
      setState(() {
        final item = _tempMarkers.removeAt(index);
        final addr = _addresses.removeAt(index);
        _tempMarkers.insert(index + 1, item);
        _addresses.insert(index + 1, addr);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Сортировка точек'),
        backgroundColor: const Color(0xFFE53935),
        actions: [
          IconButton(icon: const Icon(Icons.check), onPressed: () { widget.onSave(_tempMarkers); Navigator.pop(context); }),
        ],
      ),
      body: ListView.builder(
        itemCount: _tempMarkers.length,
        itemBuilder: (context, index) {
          return Card(
            margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            child: ListTile(
              leading: CircleAvatar(backgroundColor: Colors.red, child: Text('${index + 1}', style: const TextStyle(color: Colors.white))),
              title: Text(_addresses[index], style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
              subtitle: Text('(${_tempMarkers[index].latitude.toStringAsFixed(4)}, ${_tempMarkers[index].longitude.toStringAsFixed(4)})', style: const TextStyle(fontSize: 10, color: Colors.grey)),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(icon: const Icon(Icons.delete, color: Colors.red), onPressed: () { setState(() { _tempMarkers.removeAt(index); _addresses.removeAt(index); }); }),
                  IconButton(icon: Icon(Icons.arrow_upward, color: index == 0 ? Colors.grey : Colors.blue), onPressed: index == 0 ? null : () => _moveUp(index)),
                  IconButton(icon: Icon(Icons.arrow_downward, color: index == _tempMarkers.length - 1 ? Colors.grey : Colors.blue), onPressed: index == _tempMarkers.length - 1 ? null : () => _moveDown(index)),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
