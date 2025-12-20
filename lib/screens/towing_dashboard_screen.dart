import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/towing_record.dart';
import '../services/towing_service.dart';

class TowingDashboardScreen extends StatefulWidget {
  const TowingDashboardScreen({Key? key}) : super(key: key);

  @override
  State<TowingDashboardScreen> createState() => _TowingDashboardScreenState();
}

class _TowingDashboardScreenState extends State<TowingDashboardScreen> {
  final _towingService = TowingService();
  final _searchController = TextEditingController();
  Map<String, dynamic> _stats = {};
  List<TowingRecord> _recentTowings = [];
  bool _isLoading = true;
  String? _searchResult; // Pour afficher le résultat de recherche

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _searchByPlate(String plateNumber) async {
    if (plateNumber.trim().isEmpty) {
      setState(() => _searchResult = null);
      return;
    }

    final results = await _towingService.searchByPlateNumber(plateNumber.trim());
    
    setState(() {
      if (results.isEmpty) {
        _searchResult = 'NOT_FOUND';
      } else {
        _searchResult = 'FOUND';
        // Mettre le véhicule trouvé en premier dans la liste
        _recentTowings = [results.first, ..._recentTowings.where((r) => r.id != results.first.id)];
      }
    });

    // Afficher le résultat pendant 3 secondes
    Future.delayed(Duration(seconds: 3), () {
      if (mounted) setState(() => _searchResult = null);
    });
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    
    await Future.delayed(Duration(milliseconds: 500)); // Simulate loading
    
    setState(() {
      _stats = _towingService.getStatistics();
      _recentTowings = _towingService.getActiveTowings();
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        backgroundColor: Colors.orange,
        elevation: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Tableau de Bord',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
            ),
            Text(
              'Gestion des Remorquages',
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.normal),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.refresh),
            onPressed: _loadData,
          ),
          IconButton(
            icon: Icon(Icons.filter_list),
            onPressed: () {
              // TODO: Filtres
            },
          ),
        ],
      ),
      body: _isLoading
          ? Center(child: CircularProgressIndicator(color: Colors.orange))
          : RefreshIndicator(
              color: Colors.orange,
              onRefresh: _loadData,
              child: SingleChildScrollView(
                physics: AlwaysScrollableScrollPhysics(),
                child: Column(
                  children: [
                    _buildStatisticsSection(),
                    SizedBox(height: 20),
                    _buildQuickSearchSection(),
                    if (_searchResult != null) _buildSearchResultBanner(),
                    SizedBox(height: 20),
                    _buildRecentTowingsSection(),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildStatisticsSection() {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Colors.orange, Colors.deepOrange],
        ),
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(30)),
      ),
      padding: EdgeInsets.fromLTRB(20, 20, 20, 30),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: _buildStatCard(
                  icon: Icons.local_shipping,
                  title: 'Total',
                  value: _stats['total']?.toString() ?? '0',
                  color: Colors.white,
                  textColor: Colors.orange,
                ),
              ),
              SizedBox(width: 12),
              Expanded(
                child: _buildStatCard(
                  icon: Icons.warning_amber_rounded,
                  title: 'Actifs',
                  value: _stats['active']?.toString() ?? '0',
                  color: Colors.white,
                  textColor: Colors.red,
                ),
              ),
            ],
          ),
          SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _buildStatCard(
                  icon: Icons.check_circle,
                  title: 'Libérés',
                  value: _stats['released']?.toString() ?? '0',
                  color: Colors.white,
                  textColor: Colors.green,
                ),
              ),
              SizedBox(width: 12),
              Expanded(
                child: _buildStatCard(
                  icon: Icons.attach_money,
                  title: 'Revenus',
                  value: '${(_stats['revenue'] ?? 0).toStringAsFixed(0)} DT',
                  color: Colors.white,
                  textColor: Colors.orange,
                  isLarge: true,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard({
    required IconData icon,
    required String title,
    required String value,
    required Color color,
    required Color textColor,
    bool isLarge = false,
  }) {
    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: textColor, size: 28),
          SizedBox(height: 8),
          Text(
            title,
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey[600],
              fontWeight: FontWeight.w500,
            ),
          ),
          SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              fontSize: isLarge ? 18 : 24,
              fontWeight: FontWeight.bold,
              color: textColor,
            ),
          ),
        ],
      ),
    );
  }

  // 🔍 SECTION DE RECHERCHE RAPIDE
  Widget _buildQuickSearchSection() {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 20),
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.search, color: Colors.orange, size: 24),
              SizedBox(width: 8),
              Text(
                'Recherche Rapide',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey[800],
                ),
              ),
            ],
          ),
          SizedBox(height: 12),
          TextField(
            controller: _searchController,
            decoration: InputDecoration(
              hintText: 'Ex: 123 TU 1234',
              hintStyle: TextStyle(color: Colors.grey[400]),
              prefixIcon: Icon(Icons.directions_car, color: Colors.orange),
              suffixIcon: _searchController.text.isNotEmpty
                  ? IconButton(
                      icon: Icon(Icons.clear, color: Colors.grey),
                      onPressed: () {
                        _searchController.clear();
                        setState(() => _searchResult = null);
                      },
                    )
                  : null,
              filled: true,
              fillColor: Colors.grey[50],
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: Colors.grey[200]!, width: 1),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: Colors.orange, width: 2),
              ),
            ),
            textCapitalization: TextCapitalization.characters,
            onChanged: (value) => setState(() {}),
            onSubmitted: _searchByPlate,
          ),
          SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _searchController.text.isNotEmpty
                  ? () => _searchByPlate(_searchController.text)
                  : null,
              icon: Icon(Icons.search),
              label: Text(
                'Vérifier Statut',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.orange,
                foregroundColor: Colors.white,
                padding: EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 2,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // 🚨 BANNIÈRE DE RÉSULTAT
  Widget _buildSearchResultBanner() {
    final isFound = _searchResult == 'FOUND';
    
    return Container(
      margin: EdgeInsets.fromLTRB(20, 16, 20, 0),
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isFound ? Colors.red[50] : Colors.green[50],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isFound ? Colors.red : Colors.green,
          width: 2,
        ),
      ),
      child: Row(
        children: [
          Icon(
            isFound ? Icons.warning_rounded : Icons.check_circle,
            color: isFound ? Colors.red : Colors.green,
            size: 40,
          ),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isFound ? '⚠️ VÉHICULE REMORQUÉ' : '✅ VÉHICULE NON REMORQUÉ',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: isFound ? Colors.red : Colors.green,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  isFound 
                      ? 'Matricule: ${_searchController.text.toUpperCase()}'
                      : 'Aucun remorquage pour ce véhicule',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey[700],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecentTowingsSection() {
    return Container(
      padding: EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Remorquages Actifs',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              TextButton.icon(
                onPressed: () {
                  // TODO: Voir tout
                },
                icon: Icon(Icons.arrow_forward, size: 18),
                label: Text('Voir tout'),
                style: TextButton.styleFrom(
                  foregroundColor: Colors.orange,
                ),
              ),
            ],
          ),
          SizedBox(height: 16),
          _recentTowings.isEmpty
              ? _buildEmptyState()
              : ListView.builder(
                  shrinkWrap: true,
                  physics: NeverScrollableScrollPhysics(),
                  itemCount: _recentTowings.length,
                  itemBuilder: (context, index) {
                    return _buildTowingCard(_recentTowings[index]);
                  },
                ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Container(
      padding: EdgeInsets.all(40),
      child: Column(
        children: [
          Icon(
            Icons.check_circle_outline,
            size: 80,
            color: Colors.green[300],
          ),
          SizedBox(height: 16),
          Text(
            'Aucun remorquage actif',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.grey[700],
            ),
          ),
          SizedBox(height: 8),
          Text(
            'Tous les véhicules ont été libérés',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[500],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTowingCard(TowingRecord record) {
    final formattedDate = DateFormat('dd/MM/yyyy HH:mm').format(record.towingDate);
    final statusColor = _getStatusColor(record.status);
    final statusText = _getStatusText(record.status);

    return Container(
      margin: EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey[200]!),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () => _showRecordDetails(record),
          child: Padding(
            padding: EdgeInsets.all(16),
            child: Column(
              children: [
                Row(
                  children: [
                    Container(
                      width: 50,
                      height: 50,
                      decoration: BoxDecoration(
                        color: statusColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Center(
                        child: Icon(
                          Icons.local_shipping,
                          color: statusColor,
                          size: 28,
                        ),
                      ),
                    ),
                    SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(
                                record.countryFlag,
                                style: TextStyle(fontSize: 18),
                              ),
                              SizedBox(width: 6),
                              Text(
                                record.plateNumber,
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 4),
                          Text(
                            record.vehicleModel,
                            style: TextStyle(
                              fontSize: 13,
                              color: Colors.grey[600],
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: statusColor,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        statusText,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                Divider(height: 24),
                Row(
                  children: [
                    Expanded(
                      child: _buildInfoChip(
                        Icons.access_time,
                        formattedDate,
                        Colors.blue,
                      ),
                    ),
                    SizedBox(width: 8),
                    Expanded(
                      child: _buildInfoChip(
                        Icons.place,
                        record.storageSlot,
                        Colors.orange,
                      ),
                    ),
                  ],
                ),
                if (record.unpaidAmount > 0) ...[
                  SizedBox(height: 8),
                  Container(
                    padding: EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.red.withOpacity(0.05),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: Colors.red.withOpacity(0.2),
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.attach_money, color: Colors.red, size: 18),
                        SizedBox(width: 6),
                        Text(
                          'À payer: ',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey[700],
                          ),
                        ),
                        Text(
                          '${record.unpaidAmount.toStringAsFixed(2)} DT',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: Colors.red,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                SizedBox(height: 12),
                // 🔧 BOUTONS D'ACTION
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _editPlateNumber(record),
                        icon: Icon(Icons.edit, size: 18),
                        label: Text('Modifier'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.orange,
                          side: BorderSide(color: Colors.orange),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                      ),
                    ),
                    SizedBox(width: 8),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: record.status == TowingStatus.towed
                            ? () => _releaseVehicle(record)
                            : null,
                        icon: Icon(Icons.check_circle, size: 18),
                        label: Text('Libérer'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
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
  }

  Widget _buildInfoChip(IconData icon, String text, Color color) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          SizedBox(width: 4),
          Flexible(
            child: Text(
              text,
              style: TextStyle(
                fontSize: 11,
                color: color,
                fontWeight: FontWeight.w600,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Color _getStatusColor(TowingStatus status) {
    switch (status) {
      case TowingStatus.towed:
        return Colors.orange;
      case TowingStatus.stored:
        return Colors.red;
      case TowingStatus.released:
        return Colors.green;
      case TowingStatus.cancelled:
        return Colors.grey;
    }
  }

  String _getStatusText(TowingStatus status) {
    switch (status) {
      case TowingStatus.towed:
        return 'En Transit';
      case TowingStatus.stored:
        return 'En Dépôt';
      case TowingStatus.released:
        return 'Libéré';
      case TowingStatus.cancelled:
        return 'Annulé';
    }
  }

  void _showRecordDetails(TowingRecord record) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.7,
        minChildSize: 0.5,
        maxChildSize: 0.95,
        builder: (context, scrollController) => Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Column(
            children: [
              Container(
                margin: EdgeInsets.only(top: 12),
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Padding(
                padding: EdgeInsets.all(20),
                child: Row(
                  children: [
                    Text(
                      '${record.countryFlag} ${record.plateNumber}',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Spacer(),
                    IconButton(
                      icon: Icon(Icons.close),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  controller: scrollController,
                  padding: EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildDetailSection(
                        'Informations Véhicule',
                        Icons.directions_car,
                        [
                          _buildDetailRow('Modèle', record.vehicleModel),
                          _buildDetailRow('Couleur', record.vehicleColor),
                          _buildDetailRow('Pays', '${record.countryFlag} ${record.countryCode}'),
                        ],
                      ),
                      SizedBox(height: 20),
                      _buildDetailSection(
                        'Détails Remorquage',
                        Icons.local_shipping,
                        [
                          _buildDetailRow('Motif', record.reason),
                          _buildDetailRow('Lieu', record.towingLocation),
                          _buildDetailRow('Date', DateFormat('dd/MM/yyyy HH:mm').format(record.towingDate)),
                        ],
                      ),
                      SizedBox(height: 20),
                      _buildDetailSection(
                        'Emplacement',
                        Icons.place,
                        [
                          _buildDetailRow('Dépôt', record.storageLocation),
                          _buildDetailRow('Emplacement', record.storageSlot),
                        ],
                      ),
                      SizedBox(height: 20),
                      _buildDetailSection(
                        'Agent',
                        Icons.person,
                        [
                          _buildDetailRow('Nom', record.agentName),
                          _buildDetailRow('ID', record.agentId),
                        ],
                      ),
                      if (record.notes.isNotEmpty) ...[
                        SizedBox(height: 20),
                        Text(
                          'Notes',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: 8),
                        Container(
                          width: double.infinity,
                          padding: EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.grey[100],
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(record.notes),
                        ),
                      ],
                      SizedBox(height: 20),
                      if (record.status == TowingStatus.stored) ...[
                        SizedBox(
                          width: double.infinity,
                          height: 50,
                          child: ElevatedButton.icon(
                            onPressed: () async {
                              Navigator.pop(context);
                              await _releaseVehicle(record);
                            },
                            icon: Icon(Icons.check_circle),
                            label: Text('LIBÉRER LE VÉHICULE'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.green,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          ),
                        ),
                      ],
                      SizedBox(height: 20),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDetailSection(String title, IconData icon, List<Widget> children) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, color: Colors.orange, size: 20),
            SizedBox(width: 8),
            Text(
              title,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        SizedBox(height: 12),
        Container(
          padding: EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.grey[50],
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.grey[200]!),
          ),
          child: Column(children: children),
        ),
      ],
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              color: Colors.grey[600],
              fontSize: 14,
            ),
          ),
          Flexible(
            child: Text(
              value,
              style: TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 14,
              ),
              textAlign: TextAlign.right,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _releaseVehicle(TowingRecord record) async {
    // TODO: Implémenter la libération du véhicule
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Libérer le Véhicule'),
        content: Text('Confirmez-vous la libération du véhicule ${record.plateNumber}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Annuler'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              await _towingService.releaseVehicle(
                recordId: record.id,
                releaseAgentId: 'ADMIN_001',
                paymentId: 'PAY_${DateTime.now().millisecondsSinceEpoch}',
              );
              await _loadData();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Véhicule libéré avec succès'),
                  backgroundColor: Colors.green,
                ),
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
            child: Text('Confirmer'),
          ),
        ],
      ),
    );
  }

  // ✏️ Modifier le matricule
  Future<void> _editPlateNumber(TowingRecord record) async {
    final plateController = TextEditingController(text: record.plateNumber);
    String selectedCountry = record.countryCode;

    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(Icons.edit, color: Colors.orange),
            SizedBox(width: 8),
            Text('Modifier Matricule'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DropdownButtonFormField<String>(
              value: selectedCountry,
              decoration: InputDecoration(
                labelText: 'Pays',
                prefixIcon: Icon(Icons.flag),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              items: [
                DropdownMenuItem(value: 'TN', child: Text('🇹🇳 Tunisie')),
                DropdownMenuItem(value: 'FR', child: Text('🇫🇷 France')),
                DropdownMenuItem(value: 'DZ', child: Text('🇩🇿 Algérie')),
                DropdownMenuItem(value: 'MA', child: Text('🇲🇦 Maroc')),
                DropdownMenuItem(value: 'LY', child: Text('🇱🇾 Libye')),
              ],
              onChanged: (value) {
                if (value != null) selectedCountry = value;
              },
            ),
            SizedBox(height: 16),
            TextField(
              controller: plateController,
              decoration: InputDecoration(
                labelText: 'Nouveau Matricule',
                hintText: 'Ex: 123 TU 1234',
                prefixIcon: Icon(Icons.directions_car),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              textCapitalization: TextCapitalization.characters,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Annuler'),
          ),
          ElevatedButton(
            onPressed: () async {
              final newPlate = plateController.text.trim();
              if (newPlate.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Le matricule ne peut pas être vide'),
                    backgroundColor: Colors.red,
                  ),
                );
                return;
              }

              Navigator.pop(context);
              
              final success = await _towingService.updatePlateNumber(
                recordId: record.id,
                newPlateNumber: newPlate,
                newCountryCode: selectedCountry,
              );

              if (success) {
                await _loadData();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Matricule modifié avec succès !'),
                    backgroundColor: Colors.green,
                  ),
                );
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
            child: Text('Modifier'),
          ),
        ],
      ),
    );
  }
}
