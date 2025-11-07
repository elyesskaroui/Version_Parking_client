import 'package:flutter/material.dart';
import 'screens/agent_towing_screen.dart';
import 'screens/user_towing_status_screen.dart';
import 'screens/towing_dashboard_screen.dart';

/// 🚀 GUIDE D'INTÉGRATION DU SYSTÈME DE REMORQUAGE
/// 
/// Ce fichier montre comment intégrer les trois écrans principaux
/// du système de gestion de remorquage dans votre application.

class TowingSystemDemo extends StatelessWidget {
  const TowingSystemDemo({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.orange,
        title: Text('Système de Remorquage'),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Logo ou titre
            Icon(
              Icons.local_shipping,
              size: 80,
              color: Colors.orange,
            ),
            SizedBox(height: 20),
            Text(
              'Gestion de Remorquage',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 10),
            Text(
              'Système professionnel de gestion des véhicules remorqués',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[600],
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 40),

            // Bouton Agent
            _buildNavigationCard(
              context,
              title: 'Interface Agent',
              subtitle: 'Enregistrer un nouveau remorquage',
              icon: Icons.badge,
              color: Colors.orange,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => AgentTowingScreen(
                      agentId: 'AGENT_001',
                      agentName: 'Ahmed Benali',
                    ),
                  ),
                );
              },
            ),
            SizedBox(height: 16),

            // Bouton Utilisateur
            _buildNavigationCard(
              context,
              title: 'Vérifier Statut',
              subtitle: 'Rechercher votre véhicule',
              icon: Icons.search,
              color: Colors.blue,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => UserTowingStatusScreen(),
                  ),
                );
              },
            ),
            SizedBox(height: 16),

            // Bouton Dashboard
            _buildNavigationCard(
              context,
              title: 'Tableau de Bord',
              subtitle: 'Statistiques et gestion',
              icon: Icons.dashboard,
              color: Colors.green,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => TowingDashboardScreen(),
                  ),
                );
              },
            ),

            SizedBox(height: 40),
            
            // Instructions
            Container(
              padding: EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      Icon(Icons.info_outline, color: Colors.orange, size: 20),
                      SizedBox(width: 8),
                      Text(
                        'Comment intégrer dans votre app',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 8),
                  Text(
                    '1. Interface Agent: Pour les agents de terrain\n'
                    '2. Vérifier Statut: Pour les propriétaires de véhicules\n'
                    '3. Tableau de Bord: Pour les administrateurs',
                    style: TextStyle(fontSize: 12, color: Colors.grey[700]),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNavigationCard(
    BuildContext context, {
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      elevation: 4,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: EdgeInsets.all(20),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: color.withOpacity(0.3)),
          ),
          child: Row(
            children: [
              Container(
                padding: EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: color, size: 32),
              ),
              SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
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
}

/// 🔧 EXEMPLE D'INTÉGRATION DANS VOTRE MAIN.DART
/// 
/// Ajoutez ceci dans votre fichier main.dart:
/// 
/// ```dart
/// import 'towing_integration_example.dart';
/// 
/// // Dans votre MaterialApp ou dans une navigation:
/// Navigator.push(
///   context,
///   MaterialPageRoute(builder: (context) => TowingSystemDemo()),
/// );
/// ```
/// 
/// OU ajoutez directement dans vos routes:
/// 
/// ```dart
/// routes: {
///   '/towing': (context) => TowingSystemDemo(),
///   '/agent-towing': (context) => AgentTowingScreen(
///     agentId: 'AGENT_001',
///     agentName: 'Nom Agent',
///   ),
///   '/check-towing': (context) => UserTowingStatusScreen(),
///   '/towing-dashboard': (context) => TowingDashboardScreen(),
/// },
/// ```

/// 📱 ACCÈS RAPIDE DEPUIS N'IMPORTE QUEL ÉCRAN
/// 
/// Pour permettre l'accès depuis n'importe où dans votre app:
/// 
/// ```dart
/// // Bouton Agent (dans votre AppBar ou menu)
/// IconButton(
///   icon: Icon(Icons.local_shipping),
///   onPressed: () {
///     Navigator.push(
///       context,
///       MaterialPageRoute(
///         builder: (context) => AgentTowingScreen(
///           agentId: currentUser.id,
///           agentName: currentUser.name,
///         ),
///       ),
///     );
///   },
/// )
/// 
/// // Bouton Utilisateur (dans l'accueil public)
/// ElevatedButton.icon(
///   icon: Icon(Icons.search),
///   label: Text('Mon véhicule a été remorqué?'),
///   onPressed: () {
///     Navigator.push(
///       context,
///       MaterialPageRoute(
///         builder: (context) => UserTowingStatusScreen(),
///       ),
///     );
///   },
/// )
/// ```

/// 🔐 GESTION DES PERMISSIONS
/// 
/// Utilisez cette logique pour contrôler l'accès:
/// 
/// ```dart
/// if (user.role == 'agent' || user.role == 'admin') {
///   // Montrer l'interface Agent
///   Navigator.push(
///     context,
///     MaterialPageRoute(
///       builder: (context) => AgentTowingScreen(
///         agentId: user.id,
///         agentName: user.fullName,
///       ),
///     ),
///   );
/// } else if (user.role == 'admin') {
///   // Montrer le tableau de bord
///   Navigator.push(
///     context,
///     MaterialPageRoute(
///       builder: (context) => TowingDashboardScreen(),
///     ),
///   );
/// } else {
///   // Interface publique
///   Navigator.push(
///     context,
///     MaterialPageRoute(
///       builder: (context) => UserTowingStatusScreen(),
///     ),
///   );
/// }
/// ```
