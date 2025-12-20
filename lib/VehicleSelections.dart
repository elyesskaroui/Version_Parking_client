import 'package:flutter/material.dart';
import 'package:openstreetmap/TimerScreen.dart';

class VehicleSelectionScreen extends StatefulWidget {
  @override
  _VehicleSelectionScreenState createState() => _VehicleSelectionScreenState();
}

class _VehicleSelectionScreenState extends State<VehicleSelectionScreen> {
  String? selectedVehicle;
  
  // Controllers pour les champs de texte
  final TextEditingController _vehicleNameController = TextEditingController();
  final TextEditingController _plateNumberController = TextEditingController();
  
  // Country selection
  String _selectedCountryCode = 'TN';
  String _selectedCountryFlag = '🇹🇳';

  final List<Vehicle> vehicles = [
    Vehicle(
      name: 'Toyota Corolla',
      plateNumber: 'AA-123-BB',
      countryFlag: '🇹🇳',
      color: Colors.orange,
      isSelected: true,
    ),
    Vehicle(
      name: 'For F-series',
      plateNumber: 'HG4676FH',
      countryFlag: '🇫🇷',
      color: Colors.blue,
      isSelected: false,
    ),
    Vehicle(
      name: 'Kia EV6',
      plateNumber: 'HG4676FH',
      countryFlag: '🇩🇪',
      color: Colors.green,
      isSelected: false,
    ),
  ];

  // Liste de couleurs pour les nouveaux véhicules
  final List<Color> availableColors = [
    Colors.orange,
    Colors.blue,
    Colors.green,
    Colors.red,
    Colors.purple,
    Colors.teal,
    Colors.amber,
    Colors.indigo,
  ];
  
  // Liste des pays avec drapeaux et styles de plaques
  final List<Map<String, dynamic>> countries = [
    {
      'code': 'TN',
      'name': 'Tunisia',
      'flag': '🇹🇳',
      'plateStyle': {
        'bgColor': Color(0xFFFFFFFF),
        'textColor': Color(0xFF000000),
        'borderColor': Color(0xFF000000),
        'leftBand': Color(0xFFE70013),
        'pattern': 'TUN',
      }
    },
    {
      'code': 'FR',
      'name': 'France',
      'flag': '🇫🇷',
      'plateStyle': {
        'bgColor': Color(0xFFFFFFFF),
        'textColor': Color(0xFF000000),
        'borderColor': Color(0xFF003399),
        'leftBand': Color(0xFF003399),
        'pattern': 'EU',
      }
    },
    {
      'code': 'DE',
      'name': 'Germany',
      'flag': '🇩🇪',
      'plateStyle': {
        'bgColor': Color(0xFFFFFFFF),
        'textColor': Color(0xFF000000),
        'borderColor': Color(0xFF000000),
        'leftBand': Color(0xFF003399),
        'pattern': 'EU',
      }
    },
    {
      'code': 'IT',
      'name': 'Italy',
      'flag': '🇮🇹',
      'plateStyle': {
        'bgColor': Color(0xFFFFFFFF),
        'textColor': Color(0xFF000000),
        'borderColor': Color(0xFF000000),
        'leftBand': Color(0xFF003399),
        'pattern': 'EU',
      }
    },
    {
      'code': 'ES',
      'name': 'Spain',
      'flag': '🇪🇸',
      'plateStyle': {
        'bgColor': Color(0xFFFFFFFF),
        'textColor': Color(0xFF000000),
        'borderColor': Color(0xFF000000),
        'leftBand': Color(0xFF003399),
        'pattern': 'EU',
      }
    },
    {
      'code': 'GB',
      'name': 'United Kingdom',
      'flag': '🇬🇧',
      'plateStyle': {
        'bgColor': Color(0xFFFFDD00),
        'textColor': Color(0xFF000000),
        'borderColor': Color(0xFF000000),
        'leftBand': Color(0xFF003399),
        'pattern': 'UK',
      }
    },
    {
      'code': 'US',
      'name': 'United States',
      'flag': '🇺🇸',
      'plateStyle': {
        'bgColor': Color(0xFFFFFFFF),
        'textColor': Color(0xFF003399),
        'borderColor': Color(0xFFB22234),
        'leftBand': Color(0xFF3C3B6E),
        'pattern': 'USA',
      }
    },
    {
      'code': 'CA',
      'name': 'Canada',
      'flag': '🇨🇦',
      'plateStyle': {
        'bgColor': Color(0xFFFFFFFF),
        'textColor': Color(0xFFFF0000),
        'borderColor': Color(0xFFFF0000),
        'leftBand': Color(0xFFFF0000),
        'pattern': 'CAN',
      }
    },
    {
      'code': 'MA',
      'name': 'Morocco',
      'flag': '🇲🇦',
      'plateStyle': {
        'bgColor': Color(0xFFFFFFFF),
        'textColor': Color(0xFF000000),
        'borderColor': Color(0xFFC1272D),
        'leftBand': Color(0xFFC1272D),
        'pattern': 'MA',
      }
    },
    {
      'code': 'DZ',
      'name': 'Algeria',
      'flag': '🇩🇿',
      'plateStyle': {
        'bgColor': Color(0xFFFFFFFF),
        'textColor': Color(0xFF000000),
        'borderColor': Color(0xFF006233),
        'leftBand': Color(0xFF006233),
        'pattern': 'DZ',
      }
    },
    {
      'code': 'SA',
      'name': 'Saudi Arabia',
      'flag': '🇸🇦',
      'plateStyle': {
        'bgColor': Color(0xFFFFFFFF),
        'textColor': Color(0xFF000000),
        'borderColor': Color(0xFF165B33),
        'leftBand': Color(0xFF165B33),
        'pattern': 'KSA',
      }
    },
    {
      'code': 'AE',
      'name': 'UAE',
      'flag': '🇦🇪',
      'plateStyle': {
        'bgColor': Color(0xFFFFFFFF),
        'textColor': Color(0xFF000000),
        'borderColor': Color(0xFFFF0000),
        'leftBand': Color(0xFF00732F),
        'pattern': 'UAE',
      }
    },
    {
      'code': 'EG',
      'name': 'Egypt',
      'flag': '🇪🇬',
      'plateStyle': {
        'bgColor': Color(0xFFFFFFFF),
        'textColor': Color(0xFF000000),
        'borderColor': Color(0xFFCE1126),
        'leftBand': Color(0xFF000000),
        'pattern': 'EGY',
      }
    },
    {
      'code': 'LY',
      'name': 'Libya',
      'flag': '🇱🇾',
      'plateStyle': {
        'bgColor': Color(0xFFFFFFFF),
        'textColor': Color(0xFF000000),
        'borderColor': Color(0xFF239E46),
        'leftBand': Color(0xFFE70013),
        'pattern': 'LY',
      }
    },
    {
      'code': 'TR',
      'name': 'Turkey',
      'flag': '🇹🇷',
      'plateStyle': {
        'bgColor': Color(0xFFFFFFFF),
        'textColor': Color(0xFF000000),
        'borderColor': Color(0xFFE30A17),
        'leftBand': Color(0xFF0052B4),
        'pattern': 'TR',
      }
    },
    {
      'code': 'JP',
      'name': 'Japan',
      'flag': '🇯🇵',
      'plateStyle': {
        'bgColor': Color(0xFFFFFFFF),
        'textColor': Color(0xFF006400),
        'borderColor': Color(0xFF006400),
        'leftBand': Color(0xFFBC002D),
        'pattern': 'JP',
      }
    },
    {
      'code': 'CN',
      'name': 'China',
      'flag': '🇨🇳',
      'plateStyle': {
        'bgColor': Color(0xFF0052B4),
        'textColor': Color(0xFFFFFFFF),
        'borderColor': Color(0xFF000000),
        'leftBand': Color(0xFFDE2910),
        'pattern': 'CHN',
      }
    },
    {
      'code': 'BE',
      'name': 'Belgium',
      'flag': '🇧🇪',
      'plateStyle': {
        'bgColor': Color(0xFFFFFFFF),
        'textColor': Color(0xFFE30613),
        'borderColor': Color(0xFF000000),
        'leftBand': Color(0xFF003399),
        'pattern': 'EU',
      }
    },
    {
      'code': 'CH',
      'name': 'Switzerland',
      'flag': '🇨🇭',
      'plateStyle': {
        'bgColor': Color(0xFFFFFFFF),
        'textColor': Color(0xFF000000),
        'borderColor': Color(0xFFFF0000),
        'leftBand': Color(0xFFFF0000),
        'pattern': 'CH',
      }
    },
    {
      'code': 'NL',
      'name': 'Netherlands',
      'flag': '🇳🇱',
      'plateStyle': {
        'bgColor': Color(0xFFFFDD00),
        'textColor': Color(0xFF000000),
        'borderColor': Color(0xFF000000),
        'leftBand': Color(0xFF003399),
        'pattern': 'EU',
      }
    },
    {
      'code': 'AT',
      'name': 'Austria',
      'flag': '🇦🇹',
      'plateStyle': {
        'bgColor': Color(0xFFFFFFFF),
        'textColor': Color(0xFF000000),
        'borderColor': Color(0xFFED2939),
        'leftBand': Color(0xFF003399),
        'pattern': 'EU',
      }
    },
    {
      'code': 'SE',
      'name': 'Sweden',
      'flag': '🇸🇪',
      'plateStyle': {
        'bgColor': Color(0xFFFFFFFF),
        'textColor': Color(0xFF000000),
        'borderColor': Color(0xFF006AA7),
        'leftBand': Color(0xFF003399),
        'pattern': 'EU',
      }
    },
    {
      'code': 'LR',
      'name': 'Liberia',
      'flag': '🇱🇷',
      'plateStyle': {
        'bgColor': Color(0xFFFFFFFF),
        'textColor': Color(0xFF000000),
        'borderColor': Color(0xFFBF0A30),
        'leftBand': Color(0xFF002868),
        'pattern': 'LR',
      }
    },
    {
      'code': 'NO',
      'name': 'Norway',
      'flag': '🇳🇴',
      'plateStyle': {
        'bgColor': Color(0xFFFFFFFF),
        'textColor': Color(0xFF000000),
        'borderColor': Color(0xFFEF2B2D),
        'leftBand': Color(0xFF002868),
        'pattern': 'N',
      }
    },
    {
      'code': 'DK',
      'name': 'Denmark',
      'flag': '🇩🇰',
      'plateStyle': {
        'bgColor': Color(0xFFFFFFFF),
        'textColor': Color(0xFFC60C30),
        'borderColor': Color(0xFFC60C30),
        'leftBand': Color(0xFF003399),
        'pattern': 'EU',
      }
    },
    {
      'code': 'PL',
      'name': 'Poland',
      'flag': '🇵🇱',
      'plateStyle': {
        'bgColor': Color(0xFFFFFFFF),
        'textColor': Color(0xFF000000),
        'borderColor': Color(0xFFDC143C),
        'leftBand': Color(0xFF003399),
        'pattern': 'EU',
      }
    },
    {
      'code': 'PT',
      'name': 'Portugal',
      'flag': '🇵🇹',
      'plateStyle': {
        'bgColor': Color(0xFFFFFFFF),
        'textColor': Color(0xFF000000),
        'borderColor': Color(0xFF006600),
        'leftBand': Color(0xFF003399),
        'pattern': 'EU',
      }
    },
    {
      'code': 'GR',
      'name': 'Greece',
      'flag': '🇬🇷',
      'plateStyle': {
        'bgColor': Color(0xFFFFFFFF),
        'textColor': Color(0xFF000000),
        'borderColor': Color(0xFF0D5EAF),
        'leftBand': Color(0xFF003399),
        'pattern': 'EU',
      }
    },
    {
      'code': 'IE',
      'name': 'Ireland',
      'flag': '🇮🇪',
      'plateStyle': {
        'bgColor': Color(0xFFFFFFFF),
        'textColor': Color(0xFF000000),
        'borderColor': Color(0xFF169B62),
        'leftBand': Color(0xFF003399),
        'pattern': 'EU',
      }
    },
    {
      'code': 'FI',
      'name': 'Finland',
      'flag': '🇫🇮',
      'plateStyle': {
        'bgColor': Color(0xFFFFFFFF),
        'textColor': Color(0xFF000000),
        'borderColor': Color(0xFF003580),
        'leftBand': Color(0xFF003399),
        'pattern': 'EU',
      }
    },
    {
      'code': 'BR',
      'name': 'Brazil',
      'flag': '🇧🇷',
      'plateStyle': {
        'bgColor': Color(0xFFFFFFFF),
        'textColor': Color(0xFF000000),
        'borderColor': Color(0xFF009739),
        'leftBand': Color(0xFF002776),
        'pattern': 'BR',
      }
    },
    {
      'code': 'MX',
      'name': 'Mexico',
      'flag': '🇲🇽',
      'plateStyle': {
        'bgColor': Color(0xFFFFFFFF),
        'textColor': Color(0xFF000000),
        'borderColor': Color(0xFF006847),
        'leftBand': Color(0xFFCE1126),
        'pattern': 'MEX',
      }
    },
    {
      'code': 'AU',
      'name': 'Australia',
      'flag': '🇦🇺',
      'plateStyle': {
        'bgColor': Color(0xFFFFFFFF),
        'textColor': Color(0xFF000000),
        'borderColor': Color(0xFF00008B),
        'leftBand': Color(0xFF00008B),
        'pattern': 'AUS',
      }
    },
  ];

  @override
  void initState() {
    super.initState();
    selectedVehicle = vehicles.firstWhere((v) => v.isSelected).name;
  }

  @override
  void dispose() {
    _vehicleNameController.dispose();
    _plateNumberController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: Colors.black87, size: 24),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Select your vehicle',
          style: TextStyle(
            color: Colors.black87,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: Padding(
        padding: EdgeInsets.all(20),
        child: Column(
          children: [
            Expanded(
              child: ListView.builder(
                itemCount: vehicles.length,
                itemBuilder: (context, index) {
                  final vehicle = vehicles[index];
                  final isSelected = selectedVehicle == vehicle.name;
                  
                  return Container(
                    margin: EdgeInsets.only(bottom: 12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isSelected ? Colors.orange : Colors.transparent,
                        width: 2,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 8,
                          offset: Offset(0, 2),
                        ),
                      ],
                    ),
                    child: ListTile(
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      leading: Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: vehicle.color.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Icon(
                          Icons.directions_car,
                          color: vehicle.color,
                          size: 28,
                        ),
                      ),
                      title: Text(
                        vehicle.name,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Colors.black87,
                        ),
                      ),
                      subtitle: Row(
                        children: [
                          Text(
                            vehicle.countryFlag,
                            style: TextStyle(fontSize: 18),
                          ),
                          SizedBox(width: 6),
                          Text(
                            vehicle.plateNumber,
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.grey[600],
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                        ],
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // ✏️ Bouton Modifier
                          IconButton(
                            icon: Icon(Icons.edit, color: Colors.orange, size: 20),
                            onPressed: () => _editVehiclePlate(index),
                            tooltip: 'Modifier le matricule',
                          ),
                          SizedBox(width: 8),
                          // ✓ Indicateur de sélection
                          isSelected
                              ? Container(
                                  width: 24,
                                  height: 24,
                                  decoration: BoxDecoration(
                                    color: Colors.orange,
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(
                                    Icons.check,
                                    color: Colors.white,
                                    size: 16,
                                  ),
                                )
                              : Container(
                                  width: 24,
                                  height: 24,
                                  decoration: BoxDecoration(
                                    border: Border.all(
                                      color: Colors.grey[300]!,
                                      width: 2,
                                    ),
                                    shape: BoxShape.circle,
                                  ),
                                ),
                        ],
                      ),
                      onTap: () {
                        setState(() {
                          selectedVehicle = vehicle.name;
                          // Update selection state
                          for (var v in vehicles) {
                            v.isSelected = v.name == vehicle.name;
                          }
                        });
                      },
                    ),
                  );
                },
              ),
            ),
            // Add new vehicle button
            Container(
              width: double.infinity,
              margin: EdgeInsets.only(bottom: 16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: Colors.orange.withOpacity(0.3),
                  width: 1,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 8,
                    offset: Offset(0, 2),
                  ),
                ],
              ),
              child: ListTile(
                contentPadding: EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                leading: Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: Colors.orange.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    Icons.add,
                    color: Colors.orange,
                    size: 24,
                  ),
                ),
                title: Text(
                  'Add new vehicle',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Colors.orange,
                  ),
                ),
                onTap: () {
                  // Handle add new vehicle
                  _showAddVehicleDialog();
                },
              ),
            ),
            // Continue button
            Container(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                onPressed: selectedVehicle != null
                    ? () {
                        // Trouver le véhicule sélectionné
                        final selectedVehicleObj = vehicles.firstWhere(
                          (v) => v.name == selectedVehicle,
                        );
                        
                        // Navigation vers TimerScreen avec démarrage automatique
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => TimerScreen(
                              parkingName: 'Parking Session',
                              pricePerHour: 1.0,
                              vehicleName: selectedVehicleObj.name,
                            ),
                          ),
                        );
                      }
                    : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.orange,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  disabledBackgroundColor: Colors.grey[300],
                ),
                child: Text(
                  'Continue',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showAddVehicleDialog() {
    // Vider les champs avant d'afficher le dialog
    _vehicleNameController.clear();
    _plateNumberController.clear();
    // Reset au pays par défaut
    _selectedCountryCode = 'TN';
    _selectedCountryFlag = '🇹🇳';
    
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => StatefulBuilder(
        builder: (BuildContext context, StateSetter setModalState) {
          return Container(
            padding: EdgeInsets.only(
              bottom: MediaQuery.of(context).viewInsets.bottom,
            ),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
            ),
            child: Padding(
              padding: EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Handle bar
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Colors.grey[300],
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  SizedBox(height: 20),
                  Text(
                    'Add New Vehicle',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: Colors.black87,
                    ),
                  ),
                  SizedBox(height: 20),
                  TextField(
                    controller: _vehicleNameController,
                    decoration: InputDecoration(
                      labelText: 'Vehicle Name',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: Colors.orange),
                      ),
                    ),
                  ),
                  SizedBox(height: 16),
                  // Preview de la plaque d'immatriculation
                  Center(
                    child: _buildLicensePlatePreview(),
                  ),
                  SizedBox(height: 16),
                  // Plate Number avec sélecteur de pays
                  Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.grey[300]!),
                    ),
                    child: Row(
                      children: [
                        // Country Selector
                        InkWell(
                          onTap: () {
                            _showCountrySelector();
                            // Mettre à jour l'état du modal après sélection
                            Future.delayed(Duration(milliseconds: 100), () {
                              setModalState(() {});
                            });
                          },
                          child: Container(
                            padding: EdgeInsets.symmetric(horizontal: 12, vertical: 16),
                            decoration: BoxDecoration(
                              color: Colors.grey[50],
                              borderRadius: BorderRadius.only(
                                topLeft: Radius.circular(12),
                                bottomLeft: Radius.circular(12),
                              ),
                              border: Border(
                                right: BorderSide(color: Colors.grey[300]!),
                              ),
                            ),
                            child: Row(
                              children: [
                                Text(
                                  _selectedCountryFlag,
                                  style: TextStyle(fontSize: 24),
                                ),
                                SizedBox(width: 4),
                                Icon(Icons.arrow_drop_down, color: Colors.grey[600]),
                              ],
                            ),
                          ),
                        ),
                        // Plate Number Input
                        Expanded(
                          child: TextField(
                            controller: _plateNumberController,
                            onChanged: (value) {
                              setModalState(() {});
                            },
                            decoration: InputDecoration(
                              labelText: 'Plate Number',
                              border: InputBorder.none,
                              contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 16),
                              focusedBorder: InputBorder.none,
                              enabledBorder: InputBorder.none,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 24),
                  Row(
                    children: [
                      Expanded(
                        child: TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: Text(
                            'Cancel',
                            style: TextStyle(
                              color: Colors.grey[600],
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                      SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () {
                            _addNewVehicle();
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.orange,
                            foregroundColor: Colors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            padding: EdgeInsets.symmetric(vertical: 16),
                          ),
                          child: Text(
                            'Add Vehicle',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
  
  // Widget pour afficher l'aperçu de la plaque d'immatriculation
  Widget _buildLicensePlatePreview() {
    final selectedCountry = countries.firstWhere(
      (country) => country['code'] == _selectedCountryCode,
      orElse: () => countries[0],
    );
    
    final plateStyle = selectedCountry['plateStyle'] as Map<String, dynamic>;
    final plateText = _plateNumberController.text.isEmpty 
        ? 'ABC 1234' 
        : _plateNumberController.text;
    
    return Container(
      width: 280,
      height: 80,
      decoration: BoxDecoration(
        color: plateStyle['bgColor'] as Color,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: plateStyle['borderColor'] as Color,
          width: 3,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          // Bande gauche avec drapeau (style EU ou autre)
          Container(
            width: 45,
            decoration: BoxDecoration(
              color: plateStyle['leftBand'] as Color,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(5),
                bottomLeft: Radius.circular(5),
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  selectedCountry['flag'] as String,
                  style: TextStyle(fontSize: 28),
                ),
                SizedBox(height: 4),
                Text(
                  plateStyle['pattern'] as String,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 9,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          // Numéro de plaque
          Expanded(
            child: Center(
              child: Text(
                plateText,
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w900,
                  color: plateStyle['textColor'] as Color,
                  letterSpacing: 2,
                  fontFamily: 'monospace',
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ),
        ],
      ),
    );
  }
  
  void _showCountrySelector() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.7,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          children: [
            // Handle bar
            Container(
              margin: EdgeInsets.only(top: 12, bottom: 8),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            // Title
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              child: Row(
                children: [
                  Icon(Icons.public, color: Colors.orange),
                  SizedBox(width: 8),
                  Text(
                    'Select Country',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: Colors.black87,
                    ),
                  ),
                ],
              ),
            ),
            Divider(height: 1),
            // Countries List
            Expanded(
              child: ListView.builder(
                itemCount: countries.length,
                padding: EdgeInsets.symmetric(vertical: 8),
                itemBuilder: (context, index) {
                  final country = countries[index];
                  final isSelected = _selectedCountryCode == country['code'];
                  
                  return InkWell(
                    onTap: () {
                      setState(() {
                        _selectedCountryCode = country['code']!;
                        _selectedCountryFlag = country['flag']!;
                      });
                      Navigator.pop(context);
                    },
                    child: Container(
                      padding: EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                      margin: EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                      decoration: BoxDecoration(
                        color: isSelected ? Colors.orange.withOpacity(0.1) : Colors.transparent,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isSelected ? Colors.orange : Colors.transparent,
                          width: 2,
                        ),
                      ),
                      child: Row(
                        children: [
                          Text(
                            country['flag']!,
                            style: TextStyle(fontSize: 32),
                          ),
                          SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  country['name']!,
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.black87,
                                  ),
                                ),
                                Text(
                                  country['code']!,
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: Colors.grey[600],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (isSelected)
                            Container(
                              width: 24,
                              height: 24,
                              decoration: BoxDecoration(
                                color: Colors.orange,
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                Icons.check,
                                color: Colors.white,
                                size: 16,
                              ),
                            ),
                        ],
                      ),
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

  void _addNewVehicle() {
    // Vérifier que les champs ne sont pas vides
    if (_vehicleNameController.text.trim().isEmpty || 
        _plateNumberController.text.trim().isEmpty) {
      // Afficher un message d'erreur
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Veuillez remplir tous les champs'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    // Validation détaillée du matricule
    final plateError = _validatePlateNumber(_plateNumberController.text.trim());
    if (plateError != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(plateError),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    // Choisir une couleur aléatoire pour le nouveau véhicule
    Color newVehicleColor = availableColors[vehicles.length % availableColors.length];

    // Créer un nouveau véhicule
    Vehicle newVehicle = Vehicle(
      name: _vehicleNameController.text.trim(),
      plateNumber: _plateNumberController.text.trim(),
      countryFlag: _selectedCountryFlag,
      color: newVehicleColor,
      isSelected: false,
    );

    // Ajouter le véhicule à la liste et mettre à jour l'interface
    setState(() {
      vehicles.add(newVehicle);
    });

    // Fermer le dialog
    Navigator.pop(context);

    // Afficher un message de confirmation
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Véhicule ajouté avec succès'),
        backgroundColor: Colors.green,
      ),
    );
  }

  // Méthode de validation des numéros de plaque
  // Retourne une chaîne (message d'erreur) ou null si valide
  String? _validatePlateNumber(String value) {
    final v = value.trim().toUpperCase();
    if (v.isEmpty) return 'Le matricule ne peut pas être vide';
    if (v.length < 2) return 'Minimum 2 caractères';
    if (v.length > 15) return 'Maximum 15 caractères';
    // Autoriser lettres/chiffres/espaces/tirets uniquement
    final allowed = RegExp(r'^[A-Z0-9\- ]+$');
    if (!allowed.hasMatch(v)) {
      return 'Utilisez seulement lettres, chiffres, tirets ou espaces';
    }
    // Éviter plusieurs tirets/espaces consécutifs
    if (RegExp(r'(\-| ){2,}').hasMatch(v)) {
      return 'Pas d\'espaces ou tirets répétés';
    }
    // Doit contenir au moins une lettre et un chiffre
    if (!RegExp(r'[A-Z]').hasMatch(v) || !RegExp(r'[0-9]').hasMatch(v)) {
      return 'Doit contenir lettres et chiffres';
    }
    return null;
  }

  // ✏️ Modifier le matricule d'un véhicule existant
  void _editVehiclePlate(int index) {
    final vehicle = vehicles[index];
    final plateController = TextEditingController(text: vehicle.plateNumber);
    String selectedCountryCode = vehicle.countryFlag == '🇹🇳' ? 'TN' 
        : vehicle.countryFlag == '🇫🇷' ? 'FR'
        : vehicle.countryFlag == '🇩🇪' ? 'DE'
        : vehicle.countryFlag == '🇮🇹' ? 'IT'
        : vehicle.countryFlag == '🇪🇸' ? 'ES'
        : 'TN';
    String selectedCountryFlag = vehicle.countryFlag;
    String? errorText;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
        title: Row(
          children: [
            Icon(Icons.edit, color: Colors.orange),
            SizedBox(width: 8),
            Text('Modifier le Matricule'),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Info du véhicule
              Container(
                padding: EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    Icon(Icons.directions_car, color: Colors.orange),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        vehicle.name,
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 16),
              
              // Sélection du pays
              DropdownButtonFormField<String>(
                value: selectedCountryCode,
                decoration: InputDecoration(
                  labelText: 'Pays',
                  prefixIcon: Icon(Icons.flag),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                items: countries.take(33).map((country) {
                  return DropdownMenuItem<String>(
                    value: country['code'] as String,
                    child: Row(
                      children: [
                        Text(
                          country['flag'] as String,
                          style: TextStyle(fontSize: 24),
                        ),
                        SizedBox(width: 8),
                        Text(country['name'] as String),
                      ],
                    ),
                  );
                }).toList(),
                onChanged: (value) {
                  if (value != null) {
                    selectedCountryCode = value;
                    final country = countries.firstWhere((c) => c['code'] == value);
                    selectedCountryFlag = country['flag'];
                  }
                },
              ),
              SizedBox(height: 16),
              
              // Champ du nouveau matricule (avec validation)
              TextField(
                controller: plateController,
                decoration: InputDecoration(
                  labelText: 'Nouveau Matricule',
                  hintText: 'Ex: AA-123-BB',
                  prefixIcon: Icon(Icons.format_list_numbered),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  filled: true,
                  fillColor: Colors.orange[50],
                  errorText: errorText,
                  helperText: '2-15 caractères, A-Z, 0-9, tiret et espace',
                  helperStyle: TextStyle(fontSize: 11),
                ),
                textCapitalization: TextCapitalization.characters,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
                onChanged: (value) {
                  setDialogState(() {
                    errorText = _validatePlateNumber(value);
                  });
                },
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Annuler'),
          ),
          ElevatedButton.icon(
            onPressed: () {
              final newPlate = plateController.text.trim();
              final validationError = _validatePlateNumber(newPlate);
              if (validationError != null) {
                setDialogState(() {
                  errorText = validationError;
                });
                return;
              }

              // Mettre à jour le véhicule
              setState(() {
                vehicles[index] = Vehicle(
                  name: vehicle.name,
                  plateNumber: newPlate,
                  countryFlag: selectedCountryFlag,
                  color: vehicle.color,
                  isSelected: vehicle.isSelected,
                );
              });

              Navigator.pop(context);

              // Message de confirmation
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Matricule modifié avec succès !'),
                  backgroundColor: Colors.green,
                ),
              );
            },
            icon: Icon(Icons.check),
            label: Text('Modifier'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.orange,
              foregroundColor: Colors.white,
            ),
          ),
        ],
        ),
      ),
    );
  }
}

class Vehicle {
  final String name;
  final String plateNumber;
  final String countryFlag;
  final Color color;
  bool isSelected;

  Vehicle({
    required this.name,
    required this.plateNumber,
    required this.countryFlag,
    required this.color,
    this.isSelected = false,
  });
}

// Classe ParkingDetailScreen (à créer dans un fichier séparé)
