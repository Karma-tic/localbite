import 'dart:async';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class OrderTrackingScreen extends StatefulWidget {
  const OrderTrackingScreen({super.key});

  @override
  State<OrderTrackingScreen> createState() => _OrderTrackingScreenState();
}

class _OrderTrackingScreenState extends State<OrderTrackingScreen> {
  // Bhopal Locations
  static const LatLng _restaurantLocation = LatLng(23.2333, 77.4344); // MP Nagar
  static const LatLng _deliveryLocation = LatLng(23.2136, 77.4326);   // Arera Colony

  GoogleMapController? _mapController;
  int _currentStage = 0; // 0: Confirmed, 1: Preparing, 2: On the way, 3: Delivered
  LatLng _partnerLocation = _restaurantLocation;
  Timer? _simulationTimer;
  Timer? _movementTimer;

  final List<String> _stages = [
    'Order Confirmed',
    'Preparing your food',
    'On the way',
    'Delivered'
  ];

  final List<String> _stageSubtitles = [
    'The restaurant has received your order',
    'Chef is working their magic',
    'Rahul is bringing your meal',
    'Enjoy your meal!'
  ];

  @override
  void initState() {
    super.initState();
    _startSimulation();
  }

  @override
  void dispose() {
    _simulationTimer?.cancel();
    _movementTimer?.cancel();
    _mapController?.dispose();
    super.dispose();
  }

  void _startSimulation() {
    // Progress through stages every 4 seconds
    _simulationTimer = Timer.periodic(const Duration(seconds: 4), (timer) {
      if (_currentStage < 3) {
        setState(() {
          _currentStage++;
        });

        if (_currentStage == 2) {
          _startMovement();
        }

        if (_currentStage == 3) {
          _movementTimer?.cancel();
          _simulationTimer?.cancel();
        }
      }
    });
  }

  void _startMovement() {
    // Move marker from restaurant to delivery address over 8 seconds (demo)
    int steps = 40;
    int currentStep = 0;
    
    double latDelta = (_deliveryLocation.latitude - _restaurantLocation.latitude) / steps;
    double lngDelta = (_deliveryLocation.longitude - _restaurantLocation.longitude) / steps;

    _movementTimer = Timer.periodic(const Duration(milliseconds: 200), (timer) {
      if (currentStep < steps) {
        setState(() {
          _partnerLocation = LatLng(
            _restaurantLocation.latitude + (latDelta * currentStep),
            _restaurantLocation.longitude + (lngDelta * currentStep),
          );
        });
        currentStep++;
        
        // Move camera to follow partner
        if (!kIsWeb) {
          _mapController?.animateCamera(CameraUpdate.newLatLng(_partnerLocation));
        }
      } else {
        timer.cancel();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Track Order', style: TextStyle(fontWeight: FontWeight.bold)),
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Column(
        children: [
          // Google Maps Section (Conditional for Web)
          Expanded(
            flex: 3,
            child: Stack(
              children: [
                if (kIsWeb)
                  _buildWebPlaceholder()
                else
                  GoogleMap(
                    initialCameraPosition: const CameraPosition(
                      target: _restaurantLocation,
                      zoom: 14,
                    ),
                    onMapCreated: (controller) => _mapController = controller,
                    markers: {
                      Marker(
                        markerId: const MarkerId('restaurant'),
                        position: _restaurantLocation,
                        infoWindow: const InfoWindow(title: 'RESTAURANT'),
                        icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueOrange),
                      ),
                      Marker(
                        markerId: const MarkerId('delivery'),
                        position: _deliveryLocation,
                        infoWindow: const InfoWindow(title: 'HOME'),
                        icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed),
                      ),
                      if (_currentStage >= 2)
                        Marker(
                          markerId: const MarkerId('partner'),
                          position: _partnerLocation,
                          infoWindow: const InfoWindow(title: 'RAHUL (DELIVERY PARTNER)'),
                          icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueAzure),
                        ),
                    },
                  ),
                // Overlay for stage info
                Positioned(
                  top: 16,
                  left: 16,
                  right: 16,
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 10)],
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.timer_outlined, color: Colors.orange),
                        const SizedBox(width: 12),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Estimated Delivery', style: TextStyle(color: Colors.grey, fontSize: 12)),
                            Text(
                              _currentStage == 3 ? 'Delivered' : 'Arriving in 25 mins',
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          
          // Progress Section
          Expanded(
            flex: 2,
            child: Container(
              padding: const EdgeInsets.all(24),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
              ),
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    _buildProgressTracker(),
                    const Divider(height: 48),
                    _buildPartnerInfo(),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWebPlaceholder() {
    return Container(
      width: double.infinity,
      color: Colors.grey.shade100,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.map_outlined, size: 60, color: Colors.grey.shade400),
          const SizedBox(height: 16),
          const Text(
            'Live Map Tracking',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
          ),
          const SizedBox(height: 8),
          Text(
            'Available on Android & iOS apps',
            style: TextStyle(color: Colors.grey.shade600),
          ),
          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.orange.withOpacity(0.1),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Text(
              'SIMULATING DELIVERY...',
              style: TextStyle(color: Colors.orange, fontWeight: FontWeight.bold, fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProgressTracker() {
    return Column(
      children: List.generate(4, (index) {
        bool isCompleted = index <= _currentStage;
        bool isCurrent = index == _currentStage;
        
        return Padding(
          padding: const EdgeInsets.only(bottom: 20.0),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Column(
                children: [
                  Container(
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: isCompleted ? Colors.green : Colors.grey.shade300,
                    ),
                    child: isCompleted
                        ? const Icon(Icons.check, color: Colors.white, size: 16)
                        : null,
                  ),
                  if (index < 3)
                    Container(
                      width: 2,
                      height: 30,
                      color: index < _currentStage ? Colors.green : Colors.grey.shade300,
                    ),
                ],
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _stages[index],
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: isCompleted ? Colors.black : Colors.grey,
                        fontSize: 15,
                      ),
                    ),
                    Text(
                      _stageSubtitles[index],
                      style: TextStyle(
                        color: isCurrent ? Colors.orange : Colors.grey.shade600,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      }),
    );
  }

  Widget _buildPartnerInfo() {
    return Row(
      children: [
        const CircleAvatar(
          radius: 25,
          backgroundColor: Color(0xFFEEEEEE),
          child: Icon(Icons.person, color: Colors.black54),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: const [
              Text('Rahul Kumar', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              Text('Your delivery partner', style: TextStyle(color: Colors.grey, fontSize: 13)),
            ],
          ),
        ),
        Container(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.green.withOpacity(0.1),
          ),
          child: IconButton(
            onPressed: () {},
            icon: const Icon(Icons.phone, color: Colors.green),
          ),
        ),
      ],
    );
  }
}
