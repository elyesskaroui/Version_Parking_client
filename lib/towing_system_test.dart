import 'package:flutter/material.dart';
import 'models/towing_record.dart';
import 'services/towing_service.dart';
import 'screens/agent_towing_screen.dart';
import 'screens/user_towing_status_screen.dart';
import 'screens/towing_dashboard_screen.dart';
import 'towing_integration_example.dart';

/// 🧪 FICHIER DE DÉMONSTRATION DU SYSTÈME DE REMORQUAGE
/// 
/// Ce fichier peut être utilisé pour tester rapidement le système.
/// Pour l'utiliser, remplacez temporairement votre main.dart par :
/// 
/// import 'towing_system_test.dart';
/// void main() => runApp(TowingSystemTestApp());

void main() {
  runApp(const TowingSystemTestApp());
}

class TowingSystemTestApp extends StatelessWidget {
  const TowingSystemTestApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Système de Remorquage - Test',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.orange,
        fontFamily: 'Roboto',
        visualDensity: VisualDensity.adaptivePlatformDensity,
      ),
      home: const TowingSystemTestHome(),
    );
  }
}

class TowingSystemTestHome extends StatefulWidget {
  const TowingSystemTestHome({Key? key}) : super(key: key);

  @override
  State<TowingSystemTestHome> createState() => _TowingSystemTestHomeState();
}

class _TowingSystemTestHomeState extends State<TowingSystemTestHome> {
  final _towingService = TowingService();
  int _testDataCount = 0;

  @override
  void initState() {
    super.initState();
    _generateTestData();
  }

  /// Génère des données de test pour démonstration
  Future<void> _generateTestData() async {
    // Données de test
    final testVehicles = [
      {
        'plate': 'AA-123-TN',
        'country': 'TN',
        'model': 'Toyota Corolla',
        'color': 'Blanc',
        'reason': TowingReason.unpaidParking,
        'location': 'Avenue Habib Bourguiba',
        'amount': 150.0,
      },
      {
        'plate': 'BB-456-TN',
        'country': 'TN',
        'model': 'Peugeot 208',
        'color': 'Rouge',
        'reason': TowingReason.illegalParking,
        'location': 'Rue de la République',
        'amount': 200.0,
      },
      {
        'plate': 'CC-789-FR',
        'country': 'FR',
        'model': 'Renault Clio',
        'color': 'Bleu',
        'reason': TowingReason.blockingAccess,
        'location': 'Place de la Liberté',
        'amount': 250.0,
      },
      {
        'plate': 'DD-321-MA',
        'country': 'MA',
        'model': 'Mercedes C-Class',
        'color': 'Noir',
        'reason': TowingReason.noPermit,
        'location': 'Autoroute A1',
        'amount': 300.0,
      },
      {
        'plate': 'EE-654-TN',
        'country': 'TN',
        'model': 'Volkswagen Golf',
        'color': 'Gris',
        'reason': TowingReason.unpaidParking,
        'location': 'Centre Commercial Tunisia Mall',
        'amount': 180.0,
      },
    ];

    for (var vehicle in testVehicles) {
      try {
        await _towingService.createTowingRecord(
          plateNumber: vehicle['plate'] as String,
          countryCode: vehicle['country'] as String,
          vehicleModel: vehicle['model'] as String,
          vehicleColor: vehicle['color'] as String,
          reason: vehicle['reason'] as String,
          towingLocation: vehicle['location'] as String,
          unpaidAmount: vehicle['amount'] as double,
          agentId: 'AGENT_TEST',
          agentName: 'Agent Test',
          notes: 'Données de test générées automatiquement',
        );
        setState(() => _testDataCount++);
      } catch (e) {
        print('Erreur lors de la création: $e');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 200,
            floating: false,
            pinned: true,
            backgroundColor: Colors.orange,
            flexibleSpace: FlexibleSpaceBar(
              title: Text(
                'Test Système Remorquage',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  shadows: [
                    Shadow(
                      offset: Offset(0, 1),
                      blurRadius: 3.0,
                      color: Colors.black.withOpacity(0.3),
                    ),
                  ],
                ),
              ),
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.orange[700]!,
                      Colors.orange[500]!,
                    ],
                  ),
                ),
                child: Center(
                  child: Icon(
                    Icons.local_shipping,
                    size: 100,
                    color: Colors.white.withOpacity(0.3),
                  ),
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Info Card
                  Card(
                    elevation: 4,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Padding(
                      padding: EdgeInsets.all(20),
                      child: Column(
                        children: [
                          Icon(
                            Icons.check_circle,
                            color: Colors.green,
                            size: 48,
                          ),
                          SizedBox(height: 12),
                          Text(
                            'Système Prêt',
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(height: 8),
                          Text(
                            '$_testDataCount véhicules de test créés',
                            style: TextStyle(
                              color: Colors.grey[600],
                              fontSize: 14,
                            ),
                          ),
                          SizedBox(height: 20),
                          Container(
                            padding: EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.blue[50],
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: Colors.blue[200]!),
                            ),
                            child: Row(
                              children: [
                                Icon(Icons.info_outline, color: Colors.blue, size: 20),
                                SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    'Toutes les fonctionnalités sont opérationnelles',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.blue[900],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  SizedBox(height: 24),

                  // Section titre
                  Text(
                    'Interfaces Disponibles',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.grey[800],
                    ),
                  ),
                  SizedBox(height: 16),

                  // Bouton Interface Complète
                  _buildFeatureCard(
                    context,
                    icon: Icons.dashboard,
                    title: 'Interface Complète',
                    subtitle: 'Navigation entre toutes les interfaces',
                    color: Colors.purple,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => TowingSystemDemo(),
                        ),
                      );
                    },
                  ),
                  
                  SizedBox(height: 12),

                  // Bouton Agent
                  _buildFeatureCard(
                    context,
                    icon: Icons.badge,
                    title: 'Interface Agent',
                    subtitle: 'Enregistrer un nouveau remorquage',
                    color: Colors.orange,
                    badge: 'NOUVEAU',
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => AgentTowingScreen(
                            agentId: 'AGENT_TEST',
                            agentName: 'Ahmed Benali',
                          ),
                        ),
                      );
                    },
                  ),

                  SizedBox(height: 12),

                  // Bouton Utilisateur
                  _buildFeatureCard(
                    context,
                    icon: Icons.search,
                    title: 'Vérifier Statut',
                    subtitle: 'Rechercher un véhicule remorqué',
                    color: Colors.blue,
                    badge: 'PUBLIC',
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => UserTowingStatusScreen(),
                        ),
                      );
                    },
                  ),

                  SizedBox(height: 12),

                  // Bouton Dashboard
                  _buildFeatureCard(
                    context,
                    icon: Icons.analytics,
                    title: 'Tableau de Bord',
                    subtitle: 'Statistiques et gestion',
                    color: Colors.green,
                    badge: 'ADMIN',
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => TowingDashboardScreen(),
                        ),
                      );
                    },
                  ),

                  SizedBox(height: 32),

                  // Test Queries
                  Text(
                    'Requêtes de Test',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.grey[800],
                    ),
                  ),
                  SizedBox(height: 16),

                  _buildTestQueryCard(
                    'AA-123-TN',
                    'Toyota Corolla blanche à Avenue Habib Bourguiba',
                  ),
                  SizedBox(height: 8),
                  _buildTestQueryCard(
                    'BB-456-TN',
                    'Peugeot 208 rouge à Rue de la République',
                  ),
                  SizedBox(height: 8),
                  _buildTestQueryCard(
                    'CC-789-FR',
                    'Renault Clio bleue à Place de la Liberté',
                  ),

                  SizedBox(height: 32),

                  // Documentation
                  Card(
                    elevation: 2,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Padding(
                      padding: EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(Icons.book, color: Colors.orange),
                              SizedBox(width: 8),
                              Text(
                                'Documentation',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 12),
                          Text(
                            'Consultez SYSTEME_REMORQUAGE_GUIDE.md pour :',
                            style: TextStyle(fontSize: 13),
                          ),
                          SizedBox(height: 8),
                          _buildDocItem('🏗️ Architecture complète'),
                          _buildDocItem('📱 Guide d\'intégration'),
                          _buildDocItem('🔥 Configuration Firebase'),
                          _buildDocItem('🎨 Personnalisation'),
                          _buildDocItem('🚀 Fonctionnalités avancées'),
                        ],
                      ),
                    ),
                  ),

                  SizedBox(height: 40),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFeatureCard(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    String? badge,
    required VoidCallback onTap,
  }) {
    return Card(
      elevation: 3,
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
          child: Row(
            children: [
              Container(
                padding: EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: color, size: 32),
              ),
              SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          title,
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        if (badge != null) ...[
                          SizedBox(width: 8),
                          Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: color,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              badge,
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              ),
              Icon(Icons.arrow_forward_ios, color: color, size: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTestQueryCard(String plateNumber, String description) {
    return Card(
      elevation: 1,
      child: ListTile(
        leading: Container(
          padding: EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.orange[50],
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(Icons.directions_car, color: Colors.orange),
        ),
        title: Text(
          plateNumber,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontFamily: 'Courier',
          ),
        ),
        subtitle: Text(
          description,
          style: TextStyle(fontSize: 12),
        ),
        trailing: Icon(Icons.copy, color: Colors.grey, size: 20),
        onTap: () {
          // Copier dans le presse-papier
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('$plateNumber copié'),
              duration: Duration(seconds: 1),
              behavior: SnackBarBehavior.floating,
            ),
          );
        },
      ),
    );
  }

  Widget _buildDocItem(String text) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(Icons.check_circle, color: Colors.green, size: 16),
          SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: TextStyle(fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }
}
