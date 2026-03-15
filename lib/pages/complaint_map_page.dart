import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../data/constants.dart';
import '../data/complaint_store.dart';
import '../models/complaint.dart';
import '../widgets/status_badge.dart';

class ComplaintMapPage extends StatefulWidget {
  final ComplaintStore store;
  const ComplaintMapPage({super.key, required this.store});
  @override
  State<ComplaintMapPage> createState() => _ComplaintMapPageState();
}

class _ComplaintMapPageState extends State<ComplaintMapPage> {
  final _mapCtrl = MapController();
  String _catFilter = 'all';
  String _statusFilter = 'all';
  Complaint? _selected;

  // Dummy coordinates for complaints (since real data doesn't have lat/lng)
  // Map complaint IDs to locations around Tashkent
  final _locations = <String, LatLng>{};

  @override
  void initState() {
    super.initState();
    _assignLocations();
  }

  void _assignLocations() {
    // Spread complaints around Tashkent area
    const baseCoords = [
      [41.311, 69.240], [41.315, 69.255], [41.308, 69.265], [41.320, 69.230],
      [41.305, 69.250], [41.318, 69.270], [41.312, 69.235], [41.325, 69.260],
      [41.302, 69.245], [41.310, 69.275], [41.322, 69.240], [41.307, 69.255],
      [41.316, 69.268], [41.303, 69.238], [41.319, 69.250], [41.309, 69.262],
    ];
    for (int i = 0; i < widget.store.complaints.length; i++) {
      final c = widget.store.complaints[i];
      final coords = baseCoords[i % baseCoords.length];
      _locations[c.id] = LatLng(coords[0] + (i * 0.001), coords[1] + (i * 0.0008));
    }
  }

  List<Complaint> get _filteredComplaints {
    var list = widget.store.complaints.toList();
    if (_catFilter != 'all') list = list.where((c) => c.category == _catFilter).toList();
    if (_statusFilter != 'all') list = list.where((c) => c.status == _statusFilter).toList();
    return list;
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'resolved': return kSuccess;
      case 'rejected': return kDanger;
      case 'inprogress': return const Color(0xFF0984E3);
      case 'new': return kPrimary;
      case 'delegated': return const Color(0xFFA29BFE);
      case 'reviewed': return kWarning;
      default: return kTextSub;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBg,
      body: ListenableBuilder(
        listenable: widget.store,
        builder: (ctx, _) {
          final complaints = _filteredComplaints;
          return Stack(
            children: [
              // Map
              FlutterMap(
                mapController: _mapCtrl,
                options: MapOptions(
                  initialCenter: const LatLng(41.311, 69.250),
                  initialZoom: 14,
                  onTap: (_, __) => setState(() => _selected = null),
                ),
                children: [
                  TileLayer(
                    urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                    userAgentPackageName: 'com.mymahalla.app',
                  ),
                  MarkerLayer(
                    markers: complaints.map((c) {
                      final pos = _locations[c.id];
                      if (pos == null) return null;
                      final color = _statusColor(c.status);
                      final cat = getCategoryById(c.category);
                      final isSelected = _selected?.id == c.id;
                      return Marker(
                        point: pos,
                        width: isSelected ? 48 : 36,
                        height: isSelected ? 48 : 36,
                        child: GestureDetector(
                          onTap: () => setState(() => _selected = c),
                          child: Container(
                            decoration: BoxDecoration(
                              color: color,
                              borderRadius: BorderRadius.circular(isSelected ? 16 : 12),
                              border: Border.all(color: Colors.white, width: isSelected ? 3 : 2),
                              boxShadow: [BoxShadow(color: color.withValues(alpha: 0.4), blurRadius: 8, offset: const Offset(0, 3))],
                            ),
                            child: Center(child: Text(cat?.icon ?? '📌', style: TextStyle(fontSize: isSelected ? 20 : 14))),
                          ),
                        ),
                      );
                    }).whereType<Marker>().toList(),
                  ),
                ],
              ),

              // Top filter bar
              Positioned(
                top: MediaQuery.of(context).padding.top + 8,
                left: 12, right: 12,
                child: Column(
                  children: [
                    // Back button + title
                    Row(
                      children: [
                        GestureDetector(
                          onTap: () => Navigator.of(context).pop(),
                          child: Container(
                            width: 44, height: 44,
                            decoration: BoxDecoration(
                              color: kCard, borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: kBorder),
                              boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.08), blurRadius: 8)],
                            ),
                            child: const Icon(Icons.arrow_back_rounded, color: kText, size: 20),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                            decoration: BoxDecoration(
                              color: kCard, borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: kBorder),
                              boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.08), blurRadius: 8)],
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.map_rounded, size: 18, color: kPrimary),
                                const SizedBox(width: 8),
                                Text('Xarita (${complaints.length} ta)', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: kText)),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    // Filter chips
                    SizedBox(
                      height: 36,
                      child: ListView(
                        scrollDirection: Axis.horizontal,
                        children: [
                          _chipFilter('Hammasi', _statusFilter == 'all', () => setState(() => _statusFilter = 'all')),
                          ...statuses.map((s) => _chipFilter(
                            s.label,
                            _statusFilter == s.id,
                            () => setState(() => _statusFilter = s.id),
                            color: s.color,
                          )),
                        ],
                      ),
                    ),
                    const SizedBox(height: 6),
                    SizedBox(
                      height: 36,
                      child: ListView(
                        scrollDirection: Axis.horizontal,
                        children: [
                          _chipFilter('Hammasi', _catFilter == 'all', () => setState(() => _catFilter = 'all')),
                          ...categories.map((cat) => _chipFilter(
                            '${cat.icon} ${cat.uz}',
                            _catFilter == cat.id,
                            () => setState(() => _catFilter = cat.id),
                            color: cat.color,
                          )),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // Bottom card for selected complaint
              if (_selected != null)
                Positioned(
                  bottom: MediaQuery.of(context).padding.bottom + 12,
                  left: 12, right: 12,
                  child: _complaintCard(_selected!),
                ),
            ],
          );
        },
      ),
    );
  }

  Widget _chipFilter(String label, bool sel, VoidCallback onTap, {Color? color}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(right: 6),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: sel ? (color ?? kPrimary) : kCard,
          borderRadius: BorderRadius.circular(10),
          border: sel ? null : Border.all(color: kBorder),
          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 4)],
        ),
        child: Text(
          label,
          style: TextStyle(fontSize: 12, fontWeight: sel ? FontWeight.w600 : FontWeight.w400, color: sel ? Colors.white : kText),
        ),
      ),
    );
  }

  Widget _complaintCard(Complaint c) {
    final cat = getCategoryById(c.category);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: kCard,
        borderRadius: BorderRadius.circular(kRadius),
        border: Border.all(color: kBorder),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.1), blurRadius: 16, offset: const Offset(0, -4))],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 44, height: 44,
                decoration: BoxDecoration(
                  color: (cat?.color ?? kPrimary).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Center(child: Text(cat?.icon ?? '', style: const TextStyle(fontSize: 22))),
              ),
              const SizedBox(width: 12),
              Expanded(child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(c.title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: kText)),
                  const SizedBox(height: 2),
                  Text(c.ticketId, style: const TextStyle(fontSize: 12, fontFamily: 'monospace', color: kTextSub)),
                ],
              )),
              StatusBadge(status: c.status),
            ],
          ),
          const SizedBox(height: 10),
          Row(children: [
            const Icon(Icons.location_on_rounded, size: 14, color: kTextSub),
            const SizedBox(width: 4),
            Expanded(child: Text(c.address, style: const TextStyle(fontSize: 13, color: kTextSub), overflow: TextOverflow.ellipsis)),
          ]),
          const SizedBox(height: 6),
          Row(children: [
            const Icon(Icons.person_rounded, size: 14, color: kTextSub),
            const SizedBox(width: 4),
            Text(c.citizenName, style: const TextStyle(fontSize: 13, color: kText)),
            const Spacer(),
            Text(cat?.uz ?? '', style: TextStyle(fontSize: 12, color: cat?.color ?? kTextSub, fontWeight: FontWeight.w500)),
          ]),
        ],
      ),
    );
  }
}
