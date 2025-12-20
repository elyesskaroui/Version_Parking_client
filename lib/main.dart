import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:location/location.dart';
import 'package:http/http.dart' as http;
import 'package:openstreetmap/VehicleSelections.dart';
import 'package:openstreetmap/appbar.dart';
import 'dart:convert';
import 'dart:async';
import 'dart:math';
import 'dart:ui';

import 'package:openstreetmap/models/parking_model.dart';
import 'package:openstreetmap/towing_integration_example.dart';
import 'package:openstreetmap/zone_selector.dart';
import 'package:openstreetmap/zone_detail.dart';

import 'Welcom.dart';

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
  home: SplashScreen(onComplete: () {}), // Page d'accueil = SplashScreen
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
  bool followUserLocation = true; // Suivi automatique de la position
  
  // Animations pour le bouton de réservation
  late AnimationController _arrowController;
  late Animation<double> _arrowAnimation;
  late AnimationController _shimmerController;
  late Animation<double> _shimmerAnimation;
  
  // Variables pour le suivi en temps réel
  double currentSpeed = 0.0; // km/h
  double currentHeading = 0.0; // degrés
  double totalDistance = 0.0; // mètres
  LatLng? previousLocation;
  
  // Variables pour la simulation GPS
  Timer? _simulationTimer;
  bool isSimulating = false;
  int simulationStep = 0; // Étape actuelle de la simulation
  
  // Trajet simulé : Ghazala → Ariana (points GPS réels)
  final List<LatLng> simulatedRoute = [
    LatLng(36.8990, 10.2700), // Ghazala (départ)
    LatLng(36.8950, 10.2650), // Vers Marsa
    LatLng(36.8900, 10.2600), // Marsa Centre
    LatLng(36.8850, 10.2500), // Gammarth
    LatLng(36.8800, 10.2400), // Vers Ariana
    LatLng(36.8750, 10.2300), // Proche Ariana
    LatLng(36.8700, 10.2200), // Ariana Centre (arrivée)
  ];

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
    
    // Animation de la flèche qui bouge
    _arrowController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );
    _arrowAnimation = Tween<double>(
      begin: 0.0,
      end: 8.0,
    ).animate(CurvedAnimation(
      parent: _arrowController,
      curve: Curves.easeInOut,
    ));
    _arrowController.repeat(reverse: true);
    
    // Animation de brillance (shimmer)
    _shimmerController = AnimationController(
      duration: const Duration(milliseconds: 2000),
      vsync: this,
    );
    _shimmerAnimation = Tween<double>(
      begin: -1.0,
      end: 2.0,
    ).animate(CurvedAnimation(
      parent: _shimmerController,
      curve: Curves.easeInOut,
    ));
    _shimmerController.repeat();
    
    _getCurrentLocation();
    _addSampleParkingSpots();
  }

  @override
  @override
  void dispose() {
    _pulseController.dispose();
    _arrowController.dispose();
    _shimmerController.dispose();
    _simulationTimer?.cancel();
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
          // Calculer la distance parcourue
          if (previousLocation != null && currentLocation != null) {
            final distance = _calculateDistance(
              previousLocation!,
              LatLng(currentLocation!.latitude!, currentLocation!.longitude!),
            );
            totalDistance += distance;
          }
          
          setState(() {
            previousLocation = currentLocation != null 
                ? LatLng(currentLocation!.latitude!, currentLocation!.longitude!)
                : null;
            currentLocation = newLocation;
            
            // Mettre à jour la vitesse (convertir m/s en km/h)
            currentSpeed = (newLocation.speed ?? 0) * 3.6;
            // Mettre à jour la direction
            currentHeading = newLocation.heading ?? 0;
            
            _updateCurrentLocationMarker();
            
            // Suivre automatiquement la position si activé
            if (followUserLocation) {
              mapController.move(
                LatLng(newLocation.latitude!, newLocation.longitude!),
                mapController.camera.zoom,
              );
            }
          });
        }
      });

    } catch (e) {
      print('Erreur de localisation détaillée: $e');
      
      // Afficher un message simple sans popup
      setState(() {
        isLoadingLocation = false;
        statusMessage = 'Position GPS non disponible';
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
    final allParkings = ParkingData.getAllParkings();
    
    parkingSpots = allParkings.map((parking) {
      MaterialColor markerColor;
      if (parking.availableSpots == 0) {
        markerColor = Colors.red;
      } else if (parking.availableSpots < 10) {
        markerColor = Colors.orange;
      } else {
        markerColor = Colors.green;
      }

      return Marker(
        width: 50.0,
        height: 50.0,
        point: parking.location,
        child: GestureDetector(
          onTap: () => _onParkingTap(parking.location, parking.name, parking.availableSpots > 0, parking),
          child: Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                colors: [markerColor.shade400, markerColor.shade600],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              boxShadow: [
                BoxShadow(
                  color: markerColor.withOpacity(0.3),
                  blurRadius: 8,
                  spreadRadius: 1,
                ),
              ],
            ),
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text(
                    'P',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  if (parking.availableSpots > 0)
                    Text(
                      '${parking.availableSpots}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 8,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      );
    }).toList();
  }

  void _onParkingTap(LatLng parkingLocation, String parkingName, bool isAvailable, ParkingSpot parkingDetails) {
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
                width: 320,
                padding: const EdgeInsets.all(20),
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 80,
                        height: 80,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: LinearGradient(
                            colors: parkingDetails.availableSpots == 0
                                ? [Colors.red.shade400, Colors.red.shade600]
                                : parkingDetails.availableSpots < 10
                                    ? [Colors.orange.shade400, Colors.orange.shade600]
                                    : [Colors.green.shade400, Colors.green.shade600],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: (parkingDetails.availableSpots == 0 ? Colors.red : parkingDetails.availableSpots < 10 ? Colors.orange : Colors.green).withOpacity(0.3),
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
                      const SizedBox(height: 8),
                      
                      Text(
                        parkingDetails.zoneName,
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey.shade600,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 16),
                      
                      // Places disponibles
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.blue.shade50,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                Icon(Icons.local_parking, color: Colors.blue.shade700, size: 20),
                                const SizedBox(width: 8),
                                const Text(
                                  'Places disponibles',
                                  style: TextStyle(fontWeight: FontWeight.w600),
                                ),
                              ],
                            ),
                            Text(
                              '${parkingDetails.availableSpots} / ${parkingDetails.totalSpots}',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Colors.blue.shade700,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      
                      // Prix
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.green.shade50,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                Icon(Icons.attach_money, color: Colors.green.shade700, size: 20),
                                const SizedBox(width: 8),
                                const Text(
                                  'Tarif',
                                  style: TextStyle(fontWeight: FontWeight.w600),
                                ),
                              ],
                            ),
                            Text(
                              '${parkingDetails.pricePerHour} DT/h',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Colors.green.shade700,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      
                      // Horaires
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.orange.shade50,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                Icon(Icons.schedule, color: Colors.orange.shade700, size: 20),
                                const SizedBox(width: 8),
                                const Text(
                                  'Horaires',
                                  style: TextStyle(fontWeight: FontWeight.w600),
                                ),
                              ],
                            ),
                            Text(
                              parkingDetails.isOpen24h ? '24h/24' : parkingDetails.openingHours,
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: Colors.orange.shade700,
                              ),
                            ),
                          ],
                        ),
                      ),
                      
                      if (parkingDetails.features.isNotEmpty) ...[
                        const SizedBox(height: 16),
                        Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            'Caractéristiques',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: Colors.grey.shade700,
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: parkingDetails.features.map((feature) {
                            return Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                              decoration: BoxDecoration(
                                color: Colors.blue.shade50,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: Colors.blue.shade200),
                              ),
                              child: Text(
                                feature,
                                style: TextStyle(
                                  fontSize: 11,
                                  color: Colors.blue.shade700,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ],
                      
                      const SizedBox(height: 20),
                      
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
                              onPressed: parkingDetails.availableSpots > 0
                                  ? () {
                                      Navigator.of(context).pop();
                                      _getRoute(parkingLocation);
                                    }
                                  : null,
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
                                    'Aller',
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

  // Calculer la distance entre deux points GPS (formule de Haversine)
  double _calculateDistance(LatLng point1, LatLng point2) {
    const double earthRadius = 6371000; // Rayon de la Terre en mètres
    
    double lat1Rad = point1.latitude * (3.141592653589793 / 180);
    double lat2Rad = point2.latitude * (3.141592653589793 / 180);
    double deltaLat = (point2.latitude - point1.latitude) * (3.141592653589793 / 180);
    double deltaLng = (point2.longitude - point1.longitude) * (3.141592653589793 / 180);
    
    double a = (deltaLat / 2).abs() * (deltaLat / 2).abs() +
        lat1Rad.abs() * lat2Rad.abs() *
        (deltaLng / 2).abs() * (deltaLng / 2).abs();
    double c = 2 * (a.abs()).abs();
    
    return earthRadius * c;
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
      setState(() {
        followUserLocation = true; // Activer le suivi automatique
      });
      mapController.move(
        LatLng(currentLocation!.latitude!, currentLocation!.longitude!),
        15.0,
      );
      _showSnackBar('Suivi de position activé');
    }
  }

  // Fonction de TEST : Simuler le mouvement (pour tester sans bouger)
  void _simulateMovement() {
    if (isSimulating) {
      // Arrêter la simulation
      _simulationTimer?.cancel();
      setState(() {
        isSimulating = false;
        simulationStep = 0; // Réinitialiser
      });
      _showSnackBar('🛑 Simulation GPS arrêtée');
      return;
    }
    
    // Démarrer la simulation depuis Ghazala
    setState(() {
      isSimulating = true;
      followUserLocation = true; // Activer le suivi automatique
      simulationStep = 0;
      
      // Positionner au départ (Ghazala)
      currentLocation = LocationData.fromMap({
        'latitude': simulatedRoute[0].latitude,
        'longitude': simulatedRoute[0].longitude,
        'accuracy': 10.0,
        'altitude': 0.0,
        'speed': 0.0,
        'speed_accuracy': 1.0,
        'heading': 0.0,
        'time': DateTime.now().millisecondsSinceEpoch.toDouble(),
      });
      _updateCurrentLocationMarker();
      mapController.move(simulatedRoute[0], 13.0);
    });
    
    _showSnackBar('🚗 Simulation Ghazala → Ariana démarrée (${simulatedRoute.length} étapes)');
    
    // Simuler un mouvement toutes les 3 secondes (suivre le trajet)
    _simulationTimer = Timer.periodic(const Duration(seconds: 3), (timer) {
      if (currentLocation == null || !isSimulating) {
        timer.cancel();
        return;
      }
      
      // Passer à l'étape suivante
      simulationStep++;
      
      // Si on a terminé le trajet, revenir au début
      if (simulationStep >= simulatedRoute.length) {
        simulationStep = 0;
        _showSnackBar('🔄 Trajet terminé ! Retour à Ghazala...');
      }
      
      LatLng nextPoint = simulatedRoute[simulationStep];
      
      // Calculer la direction vers le prochain point
      double heading = _calculateBearing(
        LatLng(currentLocation!.latitude!, currentLocation!.longitude!),
        nextPoint,
      );
      
      // Calculer la distance parcourue
      if (previousLocation != null) {
        final distance = _calculateDistance(
          previousLocation!,
          LatLng(currentLocation!.latitude!, currentLocation!.longitude!),
        );
        totalDistance += distance;
      }
      
      // Calculer la vitesse en fonction de la distance
      double stepDistance = _calculateDistance(
        LatLng(currentLocation!.latitude!, currentLocation!.longitude!),
        nextPoint,
      );
      double speed = (stepDistance / 3.0); // distance / temps = vitesse (m/s)
      double speedKmh = speed * 3.6;
      
      setState(() {
        previousLocation = currentLocation != null 
            ? LatLng(currentLocation!.latitude!, currentLocation!.longitude!)
            : null;
            
        currentLocation = LocationData.fromMap({
          'latitude': nextPoint.latitude,
          'longitude': nextPoint.longitude,
          'accuracy': 10.0,
          'altitude': 0.0,
          'speed': speed,
          'speed_accuracy': 1.0,
          'heading': heading,
          'time': DateTime.now().millisecondsSinceEpoch.toDouble(),
        });
        
        currentSpeed = speedKmh;
        currentHeading = heading;
        
        _updateCurrentLocationMarker();
        
        // Si le suivi est activé, déplacer la carte
        if (followUserLocation) {
          mapController.move(nextPoint, mapController.camera.zoom);
        }
      });
      
      // Afficher l'étape actuelle
      String locationName = _getLocationName(simulationStep);
      _showSnackBar('📍 Étape ${simulationStep + 1}/${simulatedRoute.length}: $locationName (${speedKmh.toStringAsFixed(0)} km/h)');
    });
  }
  
  // Calculer l'angle de direction entre deux points
  double _calculateBearing(LatLng from, LatLng to) {
    double lat1 = from.latitude * pi / 180;
    double lat2 = to.latitude * pi / 180;
    double dLon = (to.longitude - from.longitude) * pi / 180;
    
    double y = sin(dLon) * cos(lat2);
    double x = cos(lat1) * sin(lat2) - sin(lat1) * cos(lat2) * cos(dLon);
    double bearing = atan2(y, x);
    
    return (bearing * 180 / pi + 360) % 360; // Convertir en degrés (0-360)
  }
  
  // Obtenir le nom du lieu selon l'étape
  String _getLocationName(int step) {
    switch (step) {
      case 0: return 'Ghazala (Départ)';
      case 1: return 'Vers La Marsa';
      case 2: return 'La Marsa Centre';
      case 3: return 'Gammarth';
      case 4: return 'Vers Ariana';
      case 5: return 'Proche Ariana';
      case 6: return 'Ariana Centre (Arrivée)';
      default: return 'En route...';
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
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text(
          'ParkEasy',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w800,
            letterSpacing: 1.2,
          ),
        ),
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.white,
        elevation: 0,
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color.fromARGB(255, 245, 144, 2).withOpacity(0.95),
                Color.fromARGB(255, 246, 183, 111).withOpacity(0.95),
              ],
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 10,
                offset: Offset(0, 2),
              ),
            ],
          ),
        ),
        centerTitle: true,
        actions: [
          // Bouton GPS avec design moderne
          Container(
            margin: const EdgeInsets.only(right: 8),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                colors: [Colors.white.withOpacity(0.25), Colors.white.withOpacity(0.1)],
              ),
            ),
            child: IconButton(
              icon: const Icon(Icons.my_location_rounded, size: 22),
              onPressed: () async {
                // Afficher un message de chargement
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Row(
                      children: [
                        SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                          ),
                        ),
                        SizedBox(width: 12),
                        Text('Récupération de votre position GPS réelle...'),
                      ],
                    ),
                    duration: Duration(seconds: 5),
                  ),
                );
                
                // Forcer la mise à jour de la position
                setState(() {
                  isLoadingLocation = true;
                  statusMessage = 'Recherche GPS en cours...';
                });
                
                await _getCurrentLocation();
                
                // Afficher la position obtenue
                if (currentLocation != null) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        '✅ Position GPS obtenue:\n'
                        'Lat: ${currentLocation!.latitude!.toStringAsFixed(6)}\n'
                        'Lon: ${currentLocation!.longitude!.toStringAsFixed(6)}\n'
                        'Précision: ${currentLocation!.accuracy!.toStringAsFixed(0)}m',
                      ),
                      backgroundColor: Colors.green,
                      duration: Duration(seconds: 5),
                    ),
                  );
                }
              },
              tooltip: 'Position GPS',
              style: IconButton.styleFrom(
                backgroundColor: Colors.transparent,
                shape: const CircleBorder(),
              ),
            ),
          ),
          Container(
            margin: const EdgeInsets.only(right: 8),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                colors: [Colors.white.withOpacity(0.25), Colors.white.withOpacity(0.1)],
              ),
            ),
            child: IconButton(
              icon: const Icon(Icons.explore_rounded, size: 22),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => ZoneSelectorScreen(
                      onZoneSelected: (zone) {
                        // Naviguer vers l'écran de détails de zone
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => ZoneDetailScreen(
                              zone: zone,
                              onNavigateToParking: (location, name) {
                                _getRoute(location);
                                mapController.move(location, 15.0);
                              },
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                );
              },
              tooltip: 'Explorer les zones',
              style: IconButton.styleFrom(
                backgroundColor: Colors.transparent,
                shape: const CircleBorder(),
              ),
            ),
          ),
          if (routePoints.isNotEmpty)
            Container(
              margin: const EdgeInsets.only(right: 8),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  colors: [Colors.white.withOpacity(0.25), Colors.white.withOpacity(0.1)],
                ),
              ),
              child: IconButton(
                icon: const Icon(Icons.clear_rounded, size: 22),
                onPressed: _clearRoute,
                tooltip: 'Effacer',
                style: IconButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  shape: const CircleBorder(),
                ),
              ),
            ),
          if (navigationSteps.isNotEmpty)
            Container(
              margin: const EdgeInsets.only(right: 12),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  colors: [Colors.white.withOpacity(0.25), Colors.white.withOpacity(0.1)],
                ),
              ),
              child: IconButton(
                icon: const Icon(Icons.list_rounded, size: 22),
                onPressed: () => _showDetailedInstructions(
                  navigationSteps,
                  routePoints.isNotEmpty ? _calculateTotalDistance() : 0,
                  routePoints.isNotEmpty ? _calculateTotalDuration() : 0,
                ),
                tooltip: 'Instructions',
                style: IconButton.styleFrom(
                  backgroundColor: Colors.transparent,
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
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.location_searching,
                        size: 60,
                        color: Colors.blue,
                      ),
                      const SizedBox(height: 20),
                      Text(
                        'En attente de votre position GPS...',
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.grey.shade700,
                        ),
                      ),
                      const SizedBox(height: 30),
                      ElevatedButton.icon(
                        onPressed: _getCurrentLocation,
                        icon: const Icon(Icons.refresh),
                        label: const Text('Réessayer'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blue,
                          foregroundColor: Colors.white,
                        ),
                      ),
                    ],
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
                    onPositionChanged: (position, hasGesture) {
                      // Désactiver le suivi si l'utilisateur déplace la carte manuellement
                      if (hasGesture && followUserLocation) {
                        setState(() {
                          followUserLocation = false;
                        });
                      }
                    },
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
                    
                    // Affichage de la position GPS avec effet Glassmorphism
                    if (currentLocation != null)
                      Positioned(
                        top: 100,
                        left: 16,
                        right: 16,
                        child: Container(
                            padding: EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: [
                                  Colors.white.withOpacity(0.25),
                                  Colors.white.withOpacity(0.15),
                                ],
                              ),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: Colors.white.withOpacity(0.3),
                                width: 1.5,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.1),
                                  blurRadius: 20,
                                  offset: Offset(0, 10),
                                ),
                              ],
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(20),
                              child: BackdropFilter(
                                filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Row(
                                      children: [
                                        Container(
                                          padding: EdgeInsets.all(8),
                                          decoration: BoxDecoration(
                                            gradient: LinearGradient(
                                              colors: [Color(0xFF10B981), Color(0xFF059669)],
                                            ),
                                            borderRadius: BorderRadius.circular(12),
                                          ),
                                          child: Icon(Icons.gps_fixed_rounded, color: Colors.white, size: 20),
                                        ),
                                        SizedBox(width: 12),
                                        Text(
                                          'Position GPS en temps réel',
                                          style: TextStyle(
                                            color: Colors.white,
                                            fontWeight: FontWeight.bold,
                                            fontSize: 15,
                                            shadows: [
                                              Shadow(
                                                color: Colors.black.withOpacity(0.3),
                                                offset: Offset(0, 1),
                                                blurRadius: 3,
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                    SizedBox(height: 12),
                                    _buildGPSInfoRow(Icons.my_location_rounded, 'Latitude', '${currentLocation!.latitude!.toStringAsFixed(6)}'),
                                    SizedBox(height: 6),
                                    _buildGPSInfoRow(Icons.location_on_rounded, 'Longitude', '${currentLocation!.longitude!.toStringAsFixed(6)}'),
                                    SizedBox(height: 6),
                                    _buildGPSInfoRow(Icons.gps_fixed, 'Précision', '±${currentLocation!.accuracy!.toStringAsFixed(0)}m'),
                                    if (currentSpeed > 0) ...[
                                      SizedBox(height: 6),
                                      _buildGPSInfoRow(Icons.speed_rounded, 'Vitesse', '${currentSpeed.toStringAsFixed(1)} km/h'),
                                    ],
                                  ],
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
    bottomNavigationBar: _buildBottomBookingBar(),
    floatingActionButton: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          // 🚗 BOUTON SYSTÈME DE REMORQUAGE
          _buildModernFAB(
            heroTag: "towing",
            icon: Icons.local_shipping_rounded,
            gradientColors: [Color(0xFFFF6B35), Color(0xFFFF8C42)],
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const TowingSystemDemo(),
                ),
              );
            },
            tooltip: 'Remorquage',
          ),
          const SizedBox(height: 16),
          
          // 🧪 BOUTON SIMULATION GPS
          _buildModernFAB(
            heroTag: "simulate",
            icon: isSimulating ? Icons.pause_rounded : Icons.navigation_rounded,
            gradientColors: isSimulating 
              ? [Color(0xFF10B981), Color(0xFF059669)]
              : [Color(0xFF8B5CF6), Color(0xFF7C3AED)],
            onPressed: _simulateMovement,
            tooltip: isSimulating ? 'Arrêter' : 'Simuler GPS',
          ),
          const SizedBox(height: 16),
          
          // 🗑️ BOUTON CLEAR (conditionnel)
          if (routePoints.isNotEmpty) ...[
            _buildModernFAB(
              heroTag: "clear",
              icon: Icons.close_rounded,
              gradientColors: [Color(0xFFEF4444), Color(0xFFDC2626)],
              onPressed: _clearRoute,
              tooltip: 'Effacer',
              size: 52,
            ),
            const SizedBox(height: 16),
          ],
          
          // � BOUTON LOCALISATION
          _buildModernFAB(
            heroTag: "location",
            icon: followUserLocation ? Icons.gps_fixed_rounded : Icons.gps_not_fixed_rounded,
            gradientColors: followUserLocation
              ? [Color(0xFF10B981), Color(0xFF059669)]
              : [Color(0xFF3B82F6), Color(0xFF2563EB)],
            onPressed: _centerOnCurrentLocation,
            tooltip: followUserLocation ? 'Suivi actif' : 'Centrer',
          ),
        ],
      ),
    );
  }

  // 🎨 Widget Barre de réservation en bas - Design Premium
  Widget _buildBottomBookingBar() {
    return Container(
      height: 75,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color.fromARGB(255, 245, 144, 2).withOpacity(0.95),
            Color.fromARGB(255, 246, 183, 111).withOpacity(0.95),
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: Color.fromARGB(255, 245, 144, 2).withOpacity(0.4),
            blurRadius: 20,
            spreadRadius: 2,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: _navigateToVehicleSelection,
          splashColor: Colors.white.withOpacity(0.3),
          highlightColor: Colors.white.withOpacity(0.1),
          child: AnimatedBuilder(
            animation: _shimmerAnimation,
            builder: (context, child) {
              return Stack(
                children: [
                  // Contenu du bouton
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        // Texte et icône
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Icon(
                                Icons.event_seat_rounded,
                                color: Colors.white,
                                size: 28,
                              ),
                            ),
                            const SizedBox(width: 16),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Text(
                                  'RÉSERVER MAINTENANT',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 18,
                                    fontWeight: FontWeight.w900,
                                    letterSpacing: 1.2,
                                  ),
                                ),
                                Text(
                                  'Trouvez votre place de parking',
                                  style: TextStyle(
                                    color: Colors.white.withOpacity(0.9),
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        // Flèche avec animation de mouvement
                        AnimatedBuilder(
                          animation: _arrowAnimation,
                          builder: (context, child) {
                            return Transform.translate(
                              offset: Offset(_arrowAnimation.value, 0),
                              child: Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.2),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.arrow_forward_rounded,
                                  color: Colors.white,
                                  size: 24,
                                ),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                  // Effet de brillance (shimmer) en gris
                  Positioned.fill(
                    child: ClipRect(
                      child: Transform.translate(
                        offset: Offset(_shimmerAnimation.value * MediaQuery.of(context).size.width, 0),
                        child: Container(
                          width: 100,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.centerLeft,
                              end: Alignment.centerRight,
                              colors: [
                                Colors.transparent,
                                Colors.grey.withOpacity(0.3),
                                Colors.white.withOpacity(0.5),
                                Colors.grey.withOpacity(0.3),
                                Colors.transparent,
                              ],
                              stops: const [0.0, 0.35, 0.5, 0.65, 1.0],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  // 🎨 Widget FAB Moderne
  Widget _buildModernFAB({
    required String heroTag,
    required IconData icon,
    required List<Color> gradientColors,
    required VoidCallback onPressed,
    required String tooltip,
    double size = 56,
  }) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: gradientColors,
        ),
        boxShadow: [
          BoxShadow(
            color: gradientColors[0].withOpacity(0.4),
            blurRadius: 20,
            spreadRadius: 2,
            offset: const Offset(0, 8),
          ),
          BoxShadow(
            color: Colors.white.withOpacity(0.1),
            blurRadius: 10,
            spreadRadius: -5,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: FloatingActionButton(
        heroTag: heroTag,
        onPressed: onPressed,
        backgroundColor: Colors.transparent,
        elevation: 0,
        tooltip: tooltip,
        child: Icon(
          icon,
          color: Colors.white,
          size: size * 0.5,
        ),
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

  // 🎨 Widget pour afficher une ligne d'information GPS
  Widget _buildGPSInfoRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, color: Colors.white.withOpacity(0.9), size: 16),
        SizedBox(width: 8),
        Text(
          '$label:',
          style: TextStyle(
            color: Colors.white.withOpacity(0.8),
            fontSize: 13,
            fontWeight: FontWeight.w500,
          ),
        ),
        SizedBox(width: 6),
        Expanded(
          child: Text(
            value,
            style: TextStyle(
              color: Colors.white,
              fontSize: 13,
              fontWeight: FontWeight.w700,
              shadows: [
                Shadow(
                  color: Colors.black.withOpacity(0.3),
                  offset: Offset(0, 1),
                  blurRadius: 2,
                ),
              ],
            ),
            textAlign: TextAlign.right,
          ),
        ),
      ],
    );
  }
}