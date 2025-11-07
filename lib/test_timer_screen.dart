import 'package:flutter/material.dart';
import 'TimerScreen_NEW.dart';

/// 🧪 FICHIER DE TEST POUR TimerScreen_NEW
/// 
/// Ce fichier permet de tester rapidement le TimerScreen avec différentes configurations.
/// Pour l'utiliser : Remplacez temporairement votre main.dart par :
/// 
/// import 'test_timer_screen.dart';
/// void main() => runApp(TestTimerScreenApp());

void main() {
  runApp(const TestTimerScreenApp());
}

class TestTimerScreenApp extends StatelessWidget {
  const TestTimerScreenApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Timer Screen Test',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.orange,
        fontFamily: 'Roboto',
      ),
      home: const TimerTestLauncher(),
    );
  }
}

class TimerTestLauncher extends StatelessWidget {
  const TimerTestLauncher({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFFFF8F0),
      appBar: AppBar(
        backgroundColor: Colors.orange,
        elevation: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Timer Screen Tests',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              'Choisissez un scénario de test',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
      body: ListView(
        padding: EdgeInsets.all(20),
        children: [
          // Info Card
          Container(
            padding: EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.orange.withOpacity(0.2), Colors.orange.withOpacity(0.1)],
              ),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.orange.withOpacity(0.3), width: 2),
            ),
            child: Column(
              children: [
                Icon(Icons.info_outline, color: Colors.orange, size: 48),
                SizedBox(height: 12),
                Text(
                  'Test du Parking Timer',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1A1A1A),
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  'Testez différentes configurations du timer',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 14,
                    color: Color(0xFF757575),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 24),

          // Test 1: Configuration par défaut
          _buildTestCard(
            context,
            icon: Icons.timer,
            title: 'Test 1: Configuration Par Défaut',
            description: 'Parking simple avec paramètres standards',
            color: Colors.blue,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => TimerScreen(
                    parkingName: 'Test Parking',
                    pricePerHour: 5.0,
                    vehicleName: 'AA-123-TN',
                    autoStart: false,
                  ),
                ),
              );
            },
            details: [
              '• Parking: Test Parking',
              '• Prix: 5.0 AED/heure',
              '• Véhicule: AA-123-TN',
              '• Démarrage: Manuel',
            ],
          ),

          SizedBox(height: 16),

          // Test 2: Parking premium avec auto-start
          _buildTestCard(
            context,
            icon: Icons.flash_on,
            title: 'Test 2: Auto-Start Activé',
            description: 'Timer démarre automatiquement',
            color: Colors.orange,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => TimerScreen(
                    parkingName: 'Tunisia Mall Premium',
                    pricePerHour: 8.5,
                    vehicleName: 'BMW X5 - BB-456-TN',
                    autoStart: true,
                  ),
                ),
              );
            },
            details: [
              '• Parking: Tunisia Mall Premium',
              '• Prix: 8.5 AED/heure',
              '• Véhicule: BMW X5 - BB-456-TN',
              '• ⚡ Démarrage: Automatique',
            ],
          ),

          SizedBox(height: 16),

          // Test 3: Parking aéroport (long terme)
          _buildTestCard(
            context,
            icon: Icons.flight,
            title: 'Test 3: Parking Aéroport',
            description: 'Longue durée avec prix réduit',
            color: Colors.green,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => TimerScreen(
                    parkingName: 'Aéroport Tunis-Carthage',
                    pricePerHour: 3.0,
                    vehicleName: 'Mercedes C220 - CC-789-FR',
                    autoStart: false,
                  ),
                ),
              );
            },
            details: [
              '• Parking: Aéroport Tunis-Carthage',
              '• Prix: 3.0 AED/heure (réduit)',
              '• Véhicule: Mercedes C220',
              '• Type: Longue durée',
            ],
          ),

          SizedBox(height: 16),

          // Test 4: Parking centre-ville (cher)
          _buildTestCard(
            context,
            icon: Icons.location_city,
            title: 'Test 4: Centre-Ville Premium',
            description: 'Zone premium avec prix élevé',
            color: Colors.purple,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => TimerScreen(
                    parkingName: 'Avenue Habib Bourguiba',
                    pricePerHour: 12.0,
                    vehicleName: 'Porsche 911 - DD-321-DE',
                    autoStart: false,
                  ),
                ),
              );
            },
            details: [
              '• Parking: Avenue Habib Bourguiba',
              '• Prix: 12.0 AED/heure (premium)',
              '• Véhicule: Porsche 911',
              '• Zone: Centre-ville',
            ],
          ),

          SizedBox(height: 16),

          // Test 5: Parking gratuit (test du mode auto)
          _buildTestCard(
            context,
            icon: Icons.money_off,
            title: 'Test 5: Parking Gratuit',
            description: 'Test du mode automatique sans frais',
            color: Colors.teal,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => TimerScreen(
                    parkingName: 'Parking Gratuit Municipalité',
                    pricePerHour: 0.0,
                    vehicleName: 'Toyota Yaris - EE-654-TN',
                    autoStart: true,
                  ),
                ),
              );
            },
            details: [
              '• Parking: Parking Gratuit',
              '• Prix: Gratuit',
              '• Véhicule: Toyota Yaris',
              '• Mode: Auto avec surveillance',
            ],
          ),

          SizedBox(height: 16),

          // Test 6: Nom de véhicule long
          _buildTestCard(
            context,
            icon: Icons.text_fields,
            title: 'Test 6: Nom Long',
            description: 'Test avec nom de véhicule très long',
            color: Colors.red,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => TimerScreen(
                    parkingName: 'Parking Carrefour La Marsa Corniche',
                    pricePerHour: 4.5,
                    vehicleName: 'Range Rover Sport HSE Dynamic Black Edition - FF-999-GB',
                    autoStart: false,
                  ),
                ),
              );
            },
            details: [
              '• Test overflow des textes longs',
              '• Ellipsis et responsive design',
              '• Véhicule avec nom très long',
            ],
          ),

          SizedBox(height: 32),

          // Section: Tests des fonctionnalités
          Text(
            '🔧 Tests des Fonctionnalités',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1A1A1A),
            ),
          ),
          SizedBox(height: 16),

          _buildFeatureTestCard(
            context,
            icon: Icons.check_circle_outline,
            title: 'Mode Normal vs Auto',
            description: 'Test du sélecteur de mode',
            color: Colors.indigo,
          ),

          SizedBox(height: 12),

          _buildFeatureTestCard(
            context,
            icon: Icons.notifications_active,
            title: 'Système d\'Alertes',
            description: 'Activation/désactivation des notifications',
            color: Colors.amber,
          ),

          SizedBox(height: 12),

          _buildFeatureTestCard(
            context,
            icon: Icons.attach_money,
            title: 'Calcul du Prix',
            description: 'Animation du coût estimé',
            color: Colors.green,
          ),

          SizedBox(height: 12),

          _buildFeatureTestCard(
            context,
            icon: Icons.animation,
            title: 'Animations',
            description: 'Pulse, rotation, shimmer effects',
            color: Colors.pink,
          ),

          SizedBox(height: 32),

          // Documentation
          Container(
            padding: EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.grey.withOpacity(0.3)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.book, color: Colors.orange, size: 24),
                    SizedBox(width: 12),
                    Text(
                      'Comment utiliser',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 16),
                _buildInstructionItem(
                  '1. Choisissez un scénario de test',
                  'Cliquez sur une des cartes de test ci-dessus',
                ),
                SizedBox(height: 8),
                _buildInstructionItem(
                  '2. Testez les fonctionnalités',
                  'Mode Normal/Auto, Alertes, Durée, Prix',
                ),
                SizedBox(height: 8),
                _buildInstructionItem(
                  '3. Démarrez le timer',
                  'Appuyez sur "START TIMER" pour lancer',
                ),
                SizedBox(height: 8),
                _buildInstructionItem(
                  '4. Vérifiez les animations',
                  'Pulse, rotation, shimmer, transitions',
                ),
              ],
            ),
          ),

          SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildTestCard(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String description,
    required Color color,
    required VoidCallback onTap,
    required List<String> details,
  }) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: EdgeInsets.all(20),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                color.withOpacity(0.1),
                Colors.white,
              ],
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: color.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(icon, color: color, size: 28),
                  ),
                  SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF1A1A1A),
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          description,
                          style: TextStyle(
                            fontSize: 13,
                            color: Color(0xFF757575),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(Icons.arrow_forward_ios, color: color, size: 20),
                ],
              ),
              SizedBox(height: 16),
              Container(
                padding: EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.05),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: details
                      .map((detail) => Padding(
                            padding: EdgeInsets.symmetric(vertical: 2),
                            child: Text(
                              detail,
                              style: TextStyle(
                                fontSize: 12,
                                color: Color(0xFF1A1A1A),
                              ),
                            ),
                          ))
                      .toList(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFeatureTestCard(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String description,
    required Color color,
  }) {
    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 24),
          ),
          SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1A1A1A),
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  description,
                  style: TextStyle(
                    fontSize: 12,
                    color: Color(0xFF757575),
                  ),
                ),
              ],
            ),
          ),
          Icon(Icons.check_circle, color: Colors.green, size: 20),
        ],
      ),
    );
  }

  Widget _buildInstructionItem(String title, String description) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          margin: EdgeInsets.only(top: 2),
          padding: EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: Colors.orange.withOpacity(0.2),
            shape: BoxShape.circle,
          ),
          child: Icon(Icons.check, color: Colors.orange, size: 14),
        ),
        SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1A1A1A),
                ),
              ),
              Text(
                description,
                style: TextStyle(
                  fontSize: 12,
                  color: Color(0xFF757575),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
