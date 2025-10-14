import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:location/location.dart';
import 'package:http/http.dart' as http;
import 'package:openstreetmap/VehicleSelections.dart';
import 'package:openstreetmap/appbar.dart';
import 'dart:convert';

import 'package:openstreetmap/info.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Navigation Parking',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        useMaterial3: true,
      ),
      home: const CustomAppBar(), // Changez ici
    );
  }
}

// Modèle de véhicule
class Vehicle {
  final String id;
  final String name;
  final String type;
  final String imageUrl;
  final String licensePlate;
  final Color color;

  Vehicle({
    required this.id,
    required this.name,
    required this.type,
    required this.imageUrl,
    required this.licensePlate,
    required this.color,
  });

  @override
  String toString() => '$name ($licensePlate)';
}

class NavigationStep {
  final String instruction;
  final double distance;
  final double duration;
  final int type;
  final LatLng position;

  NavigationStep({
    required this.instruction,
    required this.distance,
    required this.duration,
    required this.type,
    required this.position,
  });

  factory NavigationStep.fromJson(Map<String, dynamic> json, List<dynamic> coordinates) {
    final int wayPointIndex = json['way_points'][0];
    final coord = coordinates[wayPointIndex];
    
    return NavigationStep(
      instruction: json['instruction'] ?? 'Continuer',
      distance: (json['distance'] ?? 0.0).toDouble(),
      duration: (json['duration'] ?? 0.0).toDouble(),
      type: json['type'] ?? 0,
      position: LatLng(coord[1], coord[0]),
    );
  }
}



  Widget _buildInfoCard({
    required String title,
    required IconData icon,
    required Color color,
    required List<Widget> children,
  }) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 10,
            spreadRadius: 1,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(icon, color: color, size: 20),
                ),
                const SizedBox(width: 12),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            ...children,
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey.shade600,
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: Colors.black87,
            ),
          ),
        ],
      ),
    );
  }


class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  _MapScreenState createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> with TickerProviderStateMixin {
  final MapController mapController = MapController();
  LocationData? currentLocation;
  List<LatLng> routePoints = [];
  List<Marker> markers = [];
  List<Marker> parkingSpots = [];
  List<NavigationStep> navigationSteps = [];
  bool isLoadingLocation = true;
  bool isLoadingRoute = false;
  String statusMessage = 'Obtention de votre position...';
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    );
    _pulseAnimation = Tween<double>(
      begin: 0.8,
      end: 1.2,
    ).animate(CurvedAnimation(
      parent: _pulseController,
      curve: Curves.easeInOut,
    ));
    _pulseController.repeat(reverse: true);
    
    _getCurrentLocation();
    _addSampleParkingSpots();
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  Future<void> _getCurrentLocation() async {
    var location = Location();

    try {
      bool serviceEnabled;
      PermissionStatus permissionGranted;

      serviceEnabled = await location.serviceEnabled();
      if (!serviceEnabled) {
        serviceEnabled = await location.requestService();
        if (!serviceEnabled) {
          setState(() {
            statusMessage = 'Service de localisation désactivé. Veuillez l\'activer dans les paramètres.';
            isLoadingLocation = false;
          });
          return;
        }
      }

      permissionGranted = await location.hasPermission();
      if (permissionGranted == PermissionStatus.denied) {
        permissionGranted = await location.requestPermission();
        if (permissionGranted != PermissionStatus.granted) {
          setState(() {
            statusMessage = 'Permission de localisation refusée. Veuillez autoriser l\'accès à la localisation.';
            isLoadingLocation = false;
          });
          return;
        }
      }

      await location.changeSettings(
        accuracy: LocationAccuracy.high,
        interval: 1000,
        distanceFilter: 10,
      );

      var userLocation = await location.getLocation().timeout(
        const Duration(seconds: 10),
        onTimeout: () {
          throw Exception('Timeout lors de l\'obtention de la position');
        },
      );

      setState(() {
        currentLocation = userLocation;
        isLoadingLocation = false;
        statusMessage = 'Position trouvée';
        _updateCurrentLocationMarker();
      });

      location.onLocationChanged.listen((LocationData newLocation) {
        if (mounted) {
          setState(() {
            currentLocation = newLocation;
            _updateCurrentLocationMarker();
          });
        }
      });

    } catch (e) {
      print('Erreur de localisation détaillée: $e');
      
      setState(() {
        currentLocation = LocationData.fromMap({
          'latitude': 36.8065,
          'longitude': 10.1815,
          'accuracy': 0.0,
          'altitude': 0.0,
          'speed': 0.0,
          'speed_accuracy': 0.0,
          'heading': 0.0,
          'time': DateTime.now().millisecondsSinceEpoch.toDouble(),
        });
        isLoadingLocation = false;
        statusMessage = 'Position par défaut utilisée (Tunis)';
        _updateCurrentLocationMarker();
      });
    }
  }

  void _showYouAreHerePopup() {
    if (currentLocation == null) return;
    
    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: '',
      barrierColor: Colors.transparent,
      transitionDuration: const Duration(milliseconds: 200),
      pageBuilder: (context, animation, secondaryAnimation) {
        return Container();
      },
      transitionBuilder: (context, animation, secondaryAnimation, child) {
        return Positioned(
          top: MediaQuery.of(context).size.height * 0.4,
          left: MediaQuery.of(context).size.width * 0.5 - 40,
          child: Transform.scale(
            scale: animation.value,
            child: Opacity(
              opacity: animation.value,
              child: Material(
                color: Colors.transparent,
                child: Container(
                  width: 80,
                  height: 30,
                ),
              ),
            ),
          ),
        );
      },
    );
    
    Future.delayed(const Duration(seconds: 2), () {
      if (Navigator.of(context).canPop()) {
        Navigator.of(context).pop();
      }
    });
  }

  void _updateCurrentLocationMarker() {
    if (currentLocation == null) return;
    
    markers.removeWhere((marker) => marker.key == const Key('current_location'));
    
    markers.add(
      Marker(
        key: const Key('current_location'),
        width: 100.0,
        height: 100.0,
        point: LatLng(currentLocation!.latitude!, currentLocation!.longitude!),
        child: GestureDetector(
          onTap: _showYouAreHerePopup,
          child: AnimatedBuilder(
            animation: _pulseAnimation,
            builder: (context, child) {
              return Transform.scale(
                scale: _pulseAnimation.value,
                child: Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        Colors.blue.withOpacity(0.3),
                        Colors.blue.withOpacity(0.1),
                        Colors.transparent,
                      ],
                    ),
                  ),
                  child: Center(
                    child: Container(
                      width: 50,
                      height: 50,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: LinearGradient(
                          colors: [Colors.blue.shade400, Colors.blue.shade600],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.blue.withOpacity(0.3),
                            blurRadius: 10,
                            spreadRadius: 2,
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.directions_car,
                        color: Colors.white,
                        size: 28,
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  void _addSampleParkingSpots() {
    parkingSpots = [
      Marker(
        width: 50.0,
        height: 50.0,
        point: const LatLng(36.8065, 10.1815),
        child: GestureDetector(
          onTap: () => _onParkingTap(const LatLng(36.8065, 10.1815), 'Parking Centre Ville', true),
          child: Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                colors: [Colors.green.shade400, Colors.green.shade600],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.green.withOpacity(0.3),
                  blurRadius: 8,
                  spreadRadius: 1,
                ),
              ],
            ),
            child: const Center(
              child: Text(
                'P',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ),
      ),
      Marker(
        width: 50.0,
        height: 50.0,
        point: const LatLng(36.8085, 10.1825),
        child: GestureDetector(
          onTap: () => _onParkingTap(const LatLng(36.8085, 10.1825), 'Parking Habib Bourguiba', false),
          child: Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                colors: [Colors.orange.shade400, Colors.orange.shade600],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.orange.withOpacity(0.3),
                  blurRadius: 8,
                  spreadRadius: 1,
                ),
              ],
            ),
            child: const Center(
              child: Text(
                'P',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ),
      ),
    ];
  }

  void _onParkingTap(LatLng parkingLocation, String parkingName, bool isAvailable) {
    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: '',
      barrierColor: Colors.black54,
      transitionDuration: const Duration(milliseconds: 300),
      pageBuilder: (context, animation, secondaryAnimation) {
        return Container();
      },
      transitionBuilder: (context, animation, secondaryAnimation, child) {
        return Transform.scale(
          scale: animation.value,
          child: Opacity(
            opacity: animation.value,
            child: AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              elevation: 10,
              backgroundColor: Colors.white,
              content: Container(
                width: 300,
                padding: const EdgeInsets.all(20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: LinearGradient(
                          colors: isAvailable 
                              ? [Colors.green.shade400, Colors.green.shade600]
                              : [Colors.orange.shade400, Colors.orange.shade600],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: (isAvailable ? Colors.green : Colors.orange).withOpacity(0.3),
                            blurRadius: 15,
                            spreadRadius: 3,
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.local_parking,
                        color: Colors.white,
                        size: 40,
                      ),
                    ),
                    const SizedBox(height: 20),
                    
                    Text(
                      parkingName,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 10),
                    
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: isAvailable ? Colors.green.shade50 : Colors.orange.shade50,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: isAvailable ? Colors.green.shade200 : Colors.orange.shade200,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            isAvailable ? Icons.check_circle : Icons.warning,
                            color: isAvailable ? Colors.green : Colors.orange,
                            size: 16,
                          ),
                          const SizedBox(width: 5),
                          Text(
                            isAvailable ? 'Disponible' : 'Limité',
                            style: TextStyle(
                              color: isAvailable ? Colors.green.shade700 : Colors.orange.shade700,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    
                    Text(
                      'Voulez-vous obtenir l\'itinéraire vers ce parking ?',
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.grey.shade700,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 25),
                    
                    Row(
                      children: [
                        Expanded(
                          child: TextButton(
                            onPressed: () => Navigator.of(context).pop(),
                            style: TextButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 15),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(25),
                                side: BorderSide(color: Colors.grey.shade300),
                              ),
                            ),
                            child: Text(
                              'Annuler',
                              style: TextStyle(
                                fontSize: 16,
                                color: Colors.grey[600],
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 15),
                        Expanded(
                          child: ElevatedButton(
                            onPressed: () {
                              Navigator.of(context).pop();
                              _getRoute(parkingLocation);
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.blue,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 15),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(25),
                              ),
                              elevation: 3,
                            ),
                            child: const Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.navigation, size: 20),
                                SizedBox(width: 8),
                                Text(
                                  'Itinéraire',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Future<void> _getRoute(LatLng destination) async {
    if (currentLocation == null) {
      _showSnackBar('Position actuelle non disponible');
      return;
    }

    setState(() {
      isLoadingRoute = true;
      navigationSteps.clear();
    });

    final start = LatLng(currentLocation!.latitude!, currentLocation!.longitude!);
    
    try {
      const String apiKey = 'eyJvcmciOiI1YjNjZTM1OTc4NTExMTAwMDFjZjYyNDgiLCJpZCI6IjBlMTlmMjk2NDJmMzQxMzRiY2ZjYzFmYmNiMmRjN2RkIiwiaCI6Im11cm11cjY0In0=';
      
      // Corps de la requête amélioré avec instructions détaillées
      final requestBody = {
        "coordinates": [
          [start.longitude, start.latitude],
          [destination.longitude, destination.latitude]
        ],
        // Paramètres pour obtenir des instructions détaillées
        "instructions": true,
        "geometry": true,
        "steps": true,
        "maneuvers": true,
        // Format de géométrie plus détaillé
        "geometry_format": "geojson",
        // Langue des instructions
        "language": "fr",
        // Unités métriques
        "units": "m",
        // Informations supplémentaires
        "extra_info": ["waytype", "steepness", "surface"],
        // Niveau de détail maximum
        "geometry_simplify": false
      };

      final response = await http.post(
        Uri.parse('https://api.openrouteservice.org/v2/directions/driving-car'),
        headers: {
          'Content-Type': 'application/json; charset=utf-8',
          'Accept': 'application/json',
          'Authorization': apiKey,
        },
        body: json.encode(requestBody),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        
        // Extraction des coordonnées de la route (géométrie détaillée)
        final List<dynamic> coords = data['features'][0]['geometry']['coordinates'];
        
        // Extraction des instructions step-by-step
        final List<dynamic> steps = data['features'][0]['properties']['segments'][0]['steps'];
        
        setState(() {
          routePoints = coords.map((coord) => LatLng(coord[1], coord[0])).toList();
          
          // Créer les étapes de navigation
          navigationSteps = steps.map((step) => NavigationStep.fromJson(step, coords)).toList();
          
          isLoadingRoute = false;
          
          // Supprimer l'ancien marqueur de destination s'il existe
          markers.removeWhere((marker) => marker.key == const Key('destination'));
          
          // Supprimer les anciens marqueurs d'instruction
          markers.removeWhere((marker) => marker.key.toString().contains('instruction_'));
          
          // Ajouter le nouveau marqueur de destination
          markers.add(
            Marker(
              key: const Key('destination'),
              width: 80.0,
              height: 80.0,
              point: destination,
              child: Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    colors: [Colors.red.shade400, Colors.red.shade600],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.red.withOpacity(0.3),
                      blurRadius: 10,
                      spreadRadius: 2,
                    ),
                  ],
                ),
                child: const Icon(Icons.location_on, color: Colors.white, size: 35),
              ),
            ),
          );

          // Ajouter des marqueurs pour les instructions importantes
          _addInstructionMarkers(navigationSteps);
        });

        // Obtenir les informations de la route
        final routeInfo = data['features'][0]['properties']['segments'][0];
        final double distance = routeInfo['distance'] / 1000; // km
        final double duration = routeInfo['duration'] / 60; // minutes
        
        // Afficher les instructions détaillées
        _showDetailedInstructions(navigationSteps, distance, duration);
        
        _showSnackBar('Itinéraire calculé: ${distance.toStringAsFixed(1)} km, ${duration.toStringAsFixed(0)} min');
        
      } else {
        throw Exception('Erreur API: ${response.statusCode} - ${response.body}');
      }
    } catch (e) {
      setState(() {
        isLoadingRoute = false;
      });
      
      print('Erreur de routage détaillée: $e');
      _showSnackBar('Erreur lors du calcul de l\'itinéraire: $e');
      
      // Fallback vers la route simulée en cas d'erreur
      _createSimulatedRoute(start, destination);
    }
  }

  // Méthode pour ajouter des marqueurs d'instruction
  void _addInstructionMarkers(List<NavigationStep> steps) {
    for (int i = 0; i < steps.length; i++) {
      final step = steps[i];
      
      // Éviter d'ajouter des marqueurs pour chaque petit segment
      if (step.distance > 100 && step.type != 11) { // Type 11 = arrive
        markers.add(
          Marker(
            key: Key('instruction_$i'),
            width: 40.0,
            height: 40.0,
            point: step.position,
            child: GestureDetector(
              onTap: () => _showStepDetails(step),
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.blue, width: 2),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.2),
                      blurRadius: 4,
                      spreadRadius: 1,
                    ),
                  ],
                ),
                child: Center(
                  child: Icon(
                    _getInstructionIcon(step.type),
                    color: Colors.blue,
                    size: 20,
                  ),
                ),
              ),
            ),
          ),
        );
      }
    }
  }

  // Méthode pour afficher les détails d'une étape
  void _showStepDetails(NavigationStep step) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        title: Row(
          children: [
            Icon(_getInstructionIcon(step.type), color: Colors.blue),
            const SizedBox(width: 10),
            const Text('Instruction'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              step.instruction,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 10),
            Text(
              'Distance: ${(step.distance / 1000).toStringAsFixed(2)} km',
              style: TextStyle(color: Colors.grey.shade600),
            ),
            Text(
              'Temps: ${(step.duration / 60).toStringAsFixed(1)} min',
              style: TextStyle(color: Colors.grey.shade600),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Fermer'),
          ),
        ],
      ),
    );
  }

  // Méthode pour obtenir l'icône appropriée selon le type d'instruction
  IconData _getInstructionIcon(int type) {
    switch (type) {
      case 0: return Icons.straight; // Continue straight
      case 1: return Icons.turn_right; // Turn right
      case 2: return Icons.turn_left; // Turn left
      case 3: return Icons.turn_sharp_right; // Turn sharp right
      case 4: return Icons.turn_sharp_left; // Turn sharp left
      case 5: return Icons.turn_slight_right; // Turn slight right
      case 6: return Icons.turn_slight_left; // Turn slight left
      case 7: return Icons.straight; // Continue straight
      case 8: return Icons.u_turn_left; // U-turn left
      case 9: return Icons.u_turn_right; // U-turn right
      case 10: return Icons.flag; // Waypoint
      case 11: return Icons.location_on; // Arrive
      case 12: return Icons.merge; // Merge
      case 13: return Icons.fork_right; // Fork right
      case 14: return Icons.fork_left; // Fork left
      default: return Icons.navigation;
    }
  }

  // Méthode pour afficher les instructions détaillées
  void _showDetailedInstructions(List<NavigationStep> steps, double distance, double duration) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.7,
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(25),
            topRight: Radius.circular(25),
          ),
        ),
        child: Column(
          children: [
            // En-tête
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.blue.shade50,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(25),
                  topRight: Radius.circular(25),
                ),
              ),
              child: Column(
                children: [
                  Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade300,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Instructions de navigation',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.blue.shade800,
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(Icons.close),
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: Colors.blue.shade100,
                          borderRadius: BorderRadius.circular(15),
                        ),
                        child: Text(
                          '${distance.toStringAsFixed(1)} km',
                          style: TextStyle(
                            color: Colors.blue.shade700,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: Colors.green.shade100,
                          borderRadius: BorderRadius.circular(15),
                        ),
                        child: Text(
                          '${duration.toStringAsFixed(0)} min',
                          style: TextStyle(
                            color: Colors.green.shade700,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            // Liste des instructions
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: steps.length,
                itemBuilder: (context, index) {
                  final step = steps[index];
                  
                  return Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.grey.shade200),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.grey.withOpacity(0.1),
                          blurRadius: 5,
                          spreadRadius: 1,
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: Colors.blue.shade50,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Icon(
                            _getInstructionIcon(step.type),
                            color: Colors.blue.shade600,
                            size: 22,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                step.instruction,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.black87,
                                ),
                              ),
                              const SizedBox(height: 4),
                              if (step.distance > 0)
                                Text(
                                  '${(step.distance / 1000).toStringAsFixed(1)} km - ${(step.duration / 60).toStringAsFixed(0)} min',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey.shade600,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _createSimulatedRoute(LatLng start, LatLng destination) {
    setState(() {
      routePoints = [
        start,
        LatLng(
          start.latitude + (destination.latitude - start.latitude) * 0.3,
          start.longitude + (destination.longitude - start.longitude) * 0.3,
        ),
        LatLng(
          start.latitude + (destination.latitude - start.latitude) * 0.7,
          start.longitude + (destination.longitude - start.longitude) * 0.7,
        ),
        destination,
      ];
      isLoadingRoute = false;
      
      // Ajouter le marqueur de destination même pour la route simulée
      markers.removeWhere((marker) => marker.key == const Key('destination'));
      markers.add(
        Marker(
          key: const Key('destination'),
          width: 80.0,
          height: 80.0,
          point: destination,
          child: Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                colors: [Colors.red.shade400, Colors.red.shade600],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.red.withOpacity(0.3),
                  blurRadius: 10,
                  spreadRadius: 2,
                ),
              ],
            ),
            child: const Icon(Icons.location_on, color: Colors.white, size: 35),
          ),
        ),
      );
    });
    
    _showSnackBar('Route simulée (configurez votre clé API pour une vraie route)');
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  void _clearRoute() {
    setState(() {
      routePoints.clear();
      navigationSteps.clear();
      markers.removeWhere((marker) => marker.key == const Key('destination'));
      markers.removeWhere((marker) => marker.key.toString().contains('instruction_'));
    });
  }

  void _centerOnCurrentLocation() {
    if (currentLocation != null) {
      mapController.move(
        LatLng(currentLocation!.latitude!, currentLocation!.longitude!),
        15.0,
      );
    }
  }

  // Fonction pour naviguer vers l'écran de sélection de véhicule
  void _navigateToVehicleSelection() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => VehicleSelectionScreen(),
      ),
    ).then((selectedVehicle) {
      if (selectedVehicle != null) {
        // Utiliser le véhicule sélectionné
        print('Véhicule sélectionné: $selectedVehicle');
        _showSnackBar('Véhicule sélectionné: ${selectedVehicle.name}');
        // Ici vous pourriez sauvegarder le véhicule sélectionné ou l'utiliser pour la réservation
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Navigation Parking',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: Colors.blue.shade600,
        foregroundColor: Colors.white,
        elevation: 4,
        shadowColor: Colors.blue.withOpacity(0.3),
        centerTitle: true,
        actions: [
          if (routePoints.isNotEmpty)
            Container(
              margin: const EdgeInsets.only(right: 8),
              child: IconButton(
                icon: const Icon(Icons.clear_all_rounded),
                onPressed: _clearRoute,
                tooltip: 'Effacer l\'itinéraire',
                style: IconButton.styleFrom(
                  backgroundColor: Colors.white.withOpacity(0.2),
                  shape: const CircleBorder(),
                ),
              ),
            ),
          if (navigationSteps.isNotEmpty)
            Container(
              margin: const EdgeInsets.only(right: 8),
              child: IconButton(
                icon: const Icon(Icons.list_alt),
                onPressed: () => _showDetailedInstructions(
                  navigationSteps,
                  routePoints.isNotEmpty ? _calculateTotalDistance() : 0,
                  routePoints.isNotEmpty ? _calculateTotalDuration() : 0,
                ),
                tooltip: 'Voir les instructions',
                style: IconButton.styleFrom(
                  backgroundColor: Colors.white.withOpacity(0.2),
                  shape: const CircleBorder(),
                ),
              ),
            ),
        ],
      ),
      body: isLoadingLocation
          ? Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.blue.shade50, Colors.white],
                ),
              ),
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.blue.withOpacity(0.1),
                            blurRadius: 20,
                            spreadRadius: 5,
                          ),
                        ],
                      ),
                      child: const CircularProgressIndicator(
                        strokeWidth: 3,
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.blue),
                      ),
                    ),
                    const SizedBox(height: 24),
                    Text(
                      statusMessage,
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.grey.shade700,
                        fontWeight: FontWeight.w500,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            )
          : currentLocation == null
              ? Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Colors.blue.shade50, Colors.white],
                    ),
                  ),
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(30),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(25),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.grey.withOpacity(0.2),
                                blurRadius: 20,
                                spreadRadius: 5,
                              ),
                            ],
                          ),
                          child: Column(
                            children: [
                              Icon(
                                Icons.location_off_rounded,
                                size: 80,
                                color: Colors.grey.shade400,
                              ),
                              const SizedBox(height: 20),
                              Text(
                                statusMessage,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 16,
                                  color: Colors.grey.shade700,
                                ),
                              ),
                              const SizedBox(height: 20),
                              ElevatedButton.icon(
                                onPressed: _getCurrentLocation,
                                icon: const Icon(Icons.refresh),
                                label: const Text('Réessayer'),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.blue,
                                  foregroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 24,
                                    vertical: 12,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(25),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              : Stack(
                  children: [
                    FlutterMap(
                      mapController: mapController,
                      options: MapOptions(
                        initialCenter: LatLng(
                          currentLocation!.latitude!,
                          currentLocation!.longitude!,
                        ),
                        initialZoom: 15.0,
                      ),
                      children: [
                        TileLayer(
                          urlTemplate: "https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png",
                          subdomains: const ['a', 'b', 'c'],
                          userAgentPackageName: 'com.example.parking_app',
                        ),
                        if (routePoints.isNotEmpty)
                          PolylineLayer(
                            polylines: [
                              Polyline(
                                points: routePoints,
                                strokeWidth: 6.0,
                                color: Colors.blue.withOpacity(0.8),
                                borderStrokeWidth: 2.0,
                                borderColor: Colors.white,
                              ),
                            ],
                          ),
                        MarkerLayer(markers: parkingSpots),
                        MarkerLayer(markers: markers),
                      ],
                    ),
                    // Carte d'information du parking en bas
                    Positioned(
                      bottom: 100,
                      left: 12,
                      right: 12,
                      child: GestureDetector(
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (context) => ParkingInfoPage(
                                parkingSpot: ParkingSpot.sample(),
                              ),
                            ),
                          );
                        },
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.85),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: Colors.white.withOpacity(0.3),
                              width: 1,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.05),
                                blurRadius: 20,
                                spreadRadius: 0,
                                offset: const Offset(0, 4),
                              ),
                              BoxShadow(
                                color: Colors.blue.withOpacity(0.1),
                                blurRadius: 30,
                                spreadRadius: -5,
                                offset: const Offset(0, 10),
                              ),
                            ],
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(20),
                            child: Container(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                  colors: [
                                    Colors.white.withOpacity(0.9),
                                    Colors.blue.shade50.withOpacity(0.3),
                                  ],
                                ),
                              ),
                              child: Padding(
                                padding: const EdgeInsets.all(18.0),
                                child: Row(
                                  children: [
                                    Container(
                                      width: 65,
                                      height: 65,
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(12),
                                        gradient: LinearGradient(
                                          begin: Alignment.topLeft,
                                          end: Alignment.bottomRight,
                                          colors: [
                                            Colors.green.shade300,
                                            Colors.green.shade500,
                                          ],
                                        ),
                                        boxShadow: [
                                          BoxShadow(
                                            color: Colors.green.withOpacity(0.2),
                                            blurRadius: 8,
                                            spreadRadius: 1,
                                            offset: const Offset(0, 2),
                                          ),
                                        ],
                                      ),
                                      child: Center(
                                        child: Text(
                                          'P',
                                          style: TextStyle(
                                            color: Colors.white,
                                            fontSize: 28,
                                            fontWeight: FontWeight.bold,
                                            shadows: [
                                              Shadow(
                                                color: Colors.black.withOpacity(0.2),
                                                blurRadius: 2,
                                                offset: const Offset(0, 1),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 15),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Text(
                                            'Parking Habib Bourguiba',
                                            style: TextStyle(
                                              fontSize: 17,
                                              fontWeight: FontWeight.bold,
                                              color: Colors.grey.shade800,
                                              letterSpacing: -0.2,
                                            ),
                                          ),
                                          const SizedBox(height: 3),
                                          Text(
                                            'Avenue Habib Bourguiba, Tunis',
                                            style: TextStyle(
                                              fontSize: 12,
                                              color: Colors.grey.shade600,
                                              fontWeight: FontWeight.w400,
                                            ),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                          const SizedBox(height: 8),
                                          Row(
                                            children: [
                                              Container(
                                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                                decoration: BoxDecoration(
                                                  color: Colors.orange.shade50,
                                                  borderRadius: BorderRadius.circular(6),
                                                  border: Border.all(
                                                    color: Colors.orange.shade200,
                                                    width: 0.5,
                                                  ),
                                                ),
                                                child: Row(
                                                  mainAxisSize: MainAxisSize.min,
                                                  children: [
                                                    Icon(
                                                      Icons.star_rounded,
                                                      color: Colors.orange.shade500,
                                                      size: 14,
                                                    ),
                                                    const SizedBox(width: 2),
                                                    Text(
                                                      '4.2',
                                                      style: TextStyle(
                                                        fontSize: 11,
                                                        fontWeight: FontWeight.w600,
                                                        color: Colors.orange.shade700,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                              const SizedBox(width: 12),
                                              Container(
                                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                                decoration: BoxDecoration(
                                                  color: Colors.blue.shade50,
                                                  borderRadius: BorderRadius.circular(8),
                                                  border: Border.all(
                                                    color: Colors.blue.shade200,
                                                    width: 0.5,
                                                  ),
                                                ),
                                                child: Text(
                                                  '\$5/per hour',
                                                  style: TextStyle(
                                                    fontSize: 12,
                                                    fontWeight: FontWeight.w700,
                                                    color: Colors.blue.shade700,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 8),
                                          Row(
                                            children: [
                                              Icon(
                                                Icons.directions_walk_rounded,
                                                color: Colors.grey.shade500,
                                                size: 14,
                                              ),
                                              const SizedBox(width: 4),
                                              Text(
                                                'Distance: 3 min walk',
                                                style: TextStyle(
                                                  fontSize: 11,
                                                  color: Colors.grey.shade600,
                                                  fontWeight: FontWeight.w500,
                                                ),
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 2),
                                          Row(
                                            children: [
                                              Icon(
                                                Icons.local_parking_rounded,
                                                color: Colors.green.shade500,
                                                size: 14,
                                              ),
                                              const SizedBox(width: 4),
                                              Text(
                                                'Available: 8 slots',
                                                style: TextStyle(
                                                  fontSize: 11,
                                                  color: Colors.green.shade600,
                                                  fontWeight: FontWeight.w500,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    GestureDetector(
                                      onTap: _navigateToVehicleSelection,
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                                        decoration: BoxDecoration(
                                          gradient: LinearGradient(
                                            begin: Alignment.topLeft,
                                            end: Alignment.bottomRight,
                                            colors: [
                                              Colors.orange.shade400,
                                              Colors.orange.shade600,
                                            ],
                                          ),
                                          borderRadius: BorderRadius.circular(25),
                                          boxShadow: [
                                            BoxShadow(
                                              color: Colors.orange.withOpacity(0.3),
                                              blurRadius: 8,
                                              spreadRadius: 0,
                                              offset: const Offset(0, 3),
                                            ),
                                          ],
                                        ),
                                        child: const Text(
                                          'Book now',
                                          style: TextStyle(
                                            color: Colors.white,
                                            fontSize: 13,
                                            fontWeight: FontWeight.w700,
                                            letterSpacing: 0.2,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    if (isLoadingRoute)
                      Positioned(
                        top: 16,
                        left: 16,
                        right: 16,
                        child: Card(
                          elevation: 10,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                          color: Colors.white,
                          child: Container(
                            padding: const EdgeInsets.all(20.0),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(20),
                              gradient: LinearGradient(
                                colors: [Colors.blue.shade50, Colors.white],
                              ),
                            ),
                            child: Row(
                              children: [
                                SizedBox(
                                  width: 24,
                                  height: 24,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 3,
                                    valueColor: AlwaysStoppedAnimation<Color>(Colors.blue.shade600),
                                  ),
                                ),
                                const SizedBox(width: 16),
                                Text(
                                  'Calcul de l\'itinéraire...',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 16,
                                    color: Colors.blue.shade700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
    floatingActionButton: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          if (routePoints.isNotEmpty)
            Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.red.withOpacity(0.3),
                    blurRadius: 15,
                    spreadRadius: 3,
                  ),
                ],
              ),
              child: FloatingActionButton(
                heroTag: "clear",
                onPressed: _clearRoute,
                backgroundColor: Colors.red.shade500,
                elevation: 8,
                child: const Icon(Icons.clear_all_rounded, color: Colors.white, size: 20),
              ),
            ),
          const SizedBox(height: 16),
          Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Colors.blue.withOpacity(0.3),
                  blurRadius: 15,
                  spreadRadius: 3,
                ),
              ],
            ),
            child: FloatingActionButton(
              heroTag: "location",
              onPressed: _centerOnCurrentLocation,
              backgroundColor: Colors.blue.shade600,
              elevation: 8,
              child: const Icon(Icons.my_location_rounded, color: Colors.white, size: 28),
            ),
          ),
        ],
      ),
    );
  }

  // Méthodes utilitaires pour calculer la distance et la durée totales
  double _calculateTotalDistance() {
    return navigationSteps.fold(0.0, (sum, step) => sum + step.distance) / 1000;
  }

  double _calculateTotalDuration() {
    return navigationSteps.fold(0.0, (sum, step) => sum + step.duration) / 60;
  }
}