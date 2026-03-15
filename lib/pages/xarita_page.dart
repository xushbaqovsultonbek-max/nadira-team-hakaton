import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../data/constants.dart';

/// Facility category for map markers
enum FacilityType { school, kindergarten, hospital }

/// A single facility point on the map
class Facility {
  final String name;
  final String district;
  final LatLng position;
  final FacilityType type;
  const Facility({required this.name, required this.district, required this.position, required this.type});
}

/// Interactive map page showing schools, kindergartens, and hospitals
class XaritaPage extends StatefulWidget {
  final VoidCallback onBack;
  const XaritaPage({super.key, required this.onBack});

  @override
  State<XaritaPage> createState() => _XaritaPageState();
}

class _XaritaPageState extends State<XaritaPage> {
  final MapController _mapController = MapController();
  FacilityType? _selectedType;
  Facility? _activeFacility;
  double _currentZoom = 6.0;

  // Uzbekistan center
  static const _defaultCenter = LatLng(41.2995, 69.2401);

  // Facility colors
  static const _typeColors = {
    FacilityType.school: Color(0xFF0984E3),
    FacilityType.kindergarten: Color(0xFF00B894),
    FacilityType.hospital: Color(0xFF6C5CE7),
  };

  static const _typeIcons = {
    FacilityType.school: Icons.school_rounded,
    FacilityType.kindergarten: Icons.child_care_rounded,
    FacilityType.hospital: Icons.local_hospital_rounded,
  };

  static const _typeLabels = {
    FacilityType.school: 'Maktablar',
    FacilityType.kindergarten: "Bog'chalar",
    FacilityType.hospital: 'Kasalxonalar',
  };

  // Sample facility data across Uzbekistan
  static final List<Facility> _facilities = [
    // === Schools (Tashkent) ===
    const Facility(name: '1-son umumiy maktab', district: 'Chilonzor tumani', position: LatLng(41.2858, 69.2078), type: FacilityType.school),
    const Facility(name: '15-son maktab', district: 'Yunusobod tumani', position: LatLng(41.3345, 69.2855), type: FacilityType.school),
    const Facility(name: '23-son maktab', district: 'Mirzo Ulug\'bek tumani', position: LatLng(41.3102, 69.3345), type: FacilityType.school),
    const Facility(name: '45-son maktab', district: 'Sergeli tumani', position: LatLng(41.2231, 69.2812), type: FacilityType.school),
    const Facility(name: '67-son maktab', district: 'Olmazor tumani', position: LatLng(41.3278, 69.2190), type: FacilityType.school),
    const Facility(name: '89-son maktab', district: 'Shayxontohur tumani', position: LatLng(41.3189, 69.2456), type: FacilityType.school),
    const Facility(name: '112-son maktab', district: 'Yakkasaroy tumani', position: LatLng(41.2934, 69.2689), type: FacilityType.school),
    const Facility(name: '5-son maktab', district: 'Bektemir tumani', position: LatLng(41.2512, 69.3345), type: FacilityType.school),
    // Schools (Other cities)
    const Facility(name: '3-son maktab', district: 'Samarqand shahri', position: LatLng(39.6542, 66.9597), type: FacilityType.school),
    const Facility(name: '7-son maktab', district: 'Buxoro shahri', position: LatLng(39.7745, 64.4226), type: FacilityType.school),
    const Facility(name: '12-son maktab', district: "Farg'ona shahri", position: LatLng(40.3834, 71.7870), type: FacilityType.school),
    const Facility(name: '9-son maktab', district: 'Andijon shahri', position: LatLng(40.7831, 72.3442), type: FacilityType.school),
    const Facility(name: '18-son maktab', district: 'Namangan shahri', position: LatLng(40.9983, 71.6726), type: FacilityType.school),
    const Facility(name: '21-son maktab', district: 'Navoiy shahri', position: LatLng(40.1033, 65.3792), type: FacilityType.school),
    const Facility(name: '6-son maktab', district: 'Nukus shahri', position: LatLng(42.4628, 59.6035), type: FacilityType.school),
    const Facility(name: '14-son maktab', district: 'Jizzax shahri', position: LatLng(40.1158, 67.8422), type: FacilityType.school),
    const Facility(name: '4-son maktab', district: 'Qarshi shahri', position: LatLng(38.8612, 65.7981), type: FacilityType.school),
    const Facility(name: '11-son maktab', district: 'Termiz shahri', position: LatLng(37.2242, 67.2783), type: FacilityType.school),
    const Facility(name: '8-son maktab', district: 'Urganch shahri', position: LatLng(41.5513, 60.6318), type: FacilityType.school),
    const Facility(name: '16-son maktab', district: 'Guliston shahri', position: LatLng(40.4897, 68.7840), type: FacilityType.school),

    // === Kindergartens ===
    const Facility(name: "1-son bog'cha", district: 'Chilonzor tumani', position: LatLng(41.2798, 69.1998), type: FacilityType.kindergarten),
    const Facility(name: "24-son bog'cha", district: 'Yunusobod tumani', position: LatLng(41.3405, 69.2755), type: FacilityType.kindergarten),
    const Facility(name: "37-son bog'cha", district: 'Mirzo Ulug\'bek tumani', position: LatLng(41.3052, 69.3245), type: FacilityType.kindergarten),
    const Facility(name: "52-son bog'cha", district: 'Sergeli tumani', position: LatLng(41.2181, 69.2712), type: FacilityType.kindergarten),
    const Facility(name: "8-son bog'cha", district: 'Olmazor tumani', position: LatLng(41.3218, 69.2290), type: FacilityType.kindergarten),
    const Facility(name: "15-son bog'cha", district: 'Shayxontohur tumani', position: LatLng(41.3239, 69.2356), type: FacilityType.kindergarten),
    const Facility(name: "3-son bog'cha", district: 'Samarqand shahri', position: LatLng(39.6602, 66.9497), type: FacilityType.kindergarten),
    const Facility(name: "7-son bog'cha", district: "Farg'ona shahri", position: LatLng(40.3784, 71.7770), type: FacilityType.kindergarten),
    const Facility(name: "11-son bog'cha", district: 'Andijon shahri', position: LatLng(40.7781, 72.3542), type: FacilityType.kindergarten),
    const Facility(name: "5-son bog'cha", district: 'Buxoro shahri', position: LatLng(39.7695, 64.4126), type: FacilityType.kindergarten),
    const Facility(name: "9-son bog'cha", district: 'Namangan shahri', position: LatLng(41.0033, 71.6626), type: FacilityType.kindergarten),
    const Facility(name: "2-son bog'cha", district: 'Nukus shahri', position: LatLng(42.4578, 59.6135), type: FacilityType.kindergarten),

    // === Hospitals ===
    const Facility(name: '1-son shahar shifoxonasi', district: 'Mirabad tumani', position: LatLng(41.3056, 69.2789), type: FacilityType.hospital),
    const Facility(name: 'Respublika klinikasi', district: 'Chilonzor tumani', position: LatLng(41.2758, 69.2178), type: FacilityType.hospital),
    const Facility(name: '3-son tuman poliklinikasi', district: 'Yunusobod tumani', position: LatLng(41.3385, 69.2955), type: FacilityType.hospital),
    const Facility(name: 'Bolalar shifoxonasi', district: 'Sergeli tumani', position: LatLng(41.2281, 69.2912), type: FacilityType.hospital),
    const Facility(name: 'Onkologiya markazi', district: 'Olmazor tumani', position: LatLng(41.3318, 69.2090), type: FacilityType.hospital),
    const Facility(name: 'Tuman shifoxonasi', district: 'Samarqand shahri', position: LatLng(39.6492, 66.9697), type: FacilityType.hospital),
    const Facility(name: 'Viloyat shifoxonasi', district: "Farg'ona shahri", position: LatLng(40.3884, 71.7970), type: FacilityType.hospital),
    const Facility(name: 'Tibbiyot markazi', district: 'Andijon shahri', position: LatLng(40.7881, 72.3342), type: FacilityType.hospital),
    const Facility(name: 'Shahar shifoxonasi', district: 'Buxoro shahri', position: LatLng(39.7795, 64.4326), type: FacilityType.hospital),
    const Facility(name: 'Tez yordam markazi', district: 'Namangan shahri', position: LatLng(40.9933, 71.6826), type: FacilityType.hospital),
    const Facility(name: 'Shahar poliklinikasi', district: 'Nukus shahri', position: LatLng(42.4678, 59.5935), type: FacilityType.hospital),
    const Facility(name: 'Tuman shifoxonasi', district: 'Qarshi shahri', position: LatLng(38.8562, 65.8081), type: FacilityType.hospital),
  ];

  List<Facility> get _filtered =>
      _selectedType == null ? _facilities : _facilities.where((f) => f.type == _selectedType).toList();

  void _selectCategory(FacilityType? type) {
    setState(() {
      _selectedType = type == _selectedType ? null : type;
      _activeFacility = null;
    });
  }

  void _onMarkerTap(Facility f) {
    setState(() => _activeFacility = f);
    _mapController.move(f.position, _currentZoom < 11 ? 11.0 : _currentZoom);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBg,
      body: Stack(children: [
        // Map
        FlutterMap(
          mapController: _mapController,
          options: MapOptions(
            initialCenter: _defaultCenter,
            initialZoom: 6.0,
            minZoom: 5.0,
            maxZoom: 18.0,
            onPositionChanged: (pos, _) {
              _currentZoom = pos.zoom;
            },
          ),
          children: [
            TileLayer(
              urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
              userAgentPackageName: 'com.mymahalla.app',
            ),
            MarkerLayer(markers: _filtered.map((f) {
              final isActive = _activeFacility == f;
              final color = _typeColors[f.type]!;
              return Marker(
                point: f.position,
                width: isActive ? 48 : 32,
                height: isActive ? 48 : 32,
                child: GestureDetector(
                  onTap: () => _onMarkerTap(f),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    decoration: BoxDecoration(
                      color: isActive ? color : color.withValues(alpha: 0.85),
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: isActive ? 3 : 2),
                      boxShadow: [
                        BoxShadow(
                          color: color.withValues(alpha: isActive ? 0.5 : 0.3),
                          blurRadius: isActive ? 12 : 6,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Icon(
                      _typeIcons[f.type],
                      color: Colors.white,
                      size: isActive ? 22 : 16,
                    ),
                  ),
                ),
              );
            }).toList()),
          ],
        ),

        // Back button
        Positioned(
          top: MediaQuery.of(context).padding.top + 8,
          left: 12,
          child: _circleButton(Icons.arrow_back_rounded, widget.onBack),
        ),

        // Zoom controls
        Positioned(
          top: MediaQuery.of(context).padding.top + 8,
          right: 12,
          child: Column(children: [
            _circleButton(Icons.add, () {
              _mapController.move(_mapController.camera.center, _currentZoom + 1);
            }),
            const SizedBox(height: 6),
            _circleButton(Icons.remove, () {
              _mapController.move(_mapController.camera.center, _currentZoom - 1);
            }),
          ]),
        ),

        // Category filter chips
        Positioned(
          top: MediaQuery.of(context).padding.top + 60,
          left: 0,
          right: 0,
          child: SizedBox(
            height: 44,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              children: [
                _filterChip(null, 'Barchasi', Icons.layers_rounded, const Color(0xFF636E72)),
                ...FacilityType.values.map((t) =>
                    _filterChip(t, _typeLabels[t]!, _typeIcons[t]!, _typeColors[t]!)),
              ],
            ),
          ),
        ),

        // Stats bar
        Positioned(
          bottom: _activeFacility != null ? 160 : 0,
          left: 0,
          right: 0,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.95),
              border: const Border(top: BorderSide(color: kBorder)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: FacilityType.values.map((t) {
                final count = _facilities.where((f) => f.type == t).length;
                return Row(children: [
                  Icon(_typeIcons[t], color: _typeColors[t], size: 18),
                  const SizedBox(width: 6),
                  Text('$count', style: TextStyle(
                    color: _typeColors[t],
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                  )),
                ]);
              }).toList(),
            ),
          ),
        ),

        // Active facility card
        if (_activeFacility != null)
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: _facilityCard(_activeFacility!),
          ),
      ]),
    );
  }

  Widget _circleButton(IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.15), blurRadius: 8)],
        ),
        child: Icon(icon, color: kText, size: 20),
      ),
    );
  }

  Widget _filterChip(FacilityType? type, String label, IconData icon, Color color) {
    final isSelected = _selectedType == type;
    return GestureDetector(
      onTap: () => _selectCategory(type),
      child: Container(
        margin: const EdgeInsets.only(right: 8),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? color : Colors.white,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: isSelected ? color : kBorder),
          boxShadow: [
            BoxShadow(color: Colors.black.withValues(alpha: 0.08), blurRadius: 4, offset: const Offset(0, 2)),
          ],
        ),
        child: Row(children: [
          Icon(icon, color: isSelected ? Colors.white : color, size: 16),
          const SizedBox(width: 6),
          Text(label, style: TextStyle(
            color: isSelected ? Colors.white : kText,
            fontSize: 13,
            fontWeight: FontWeight.w600,
          )),
        ]),
      ),
    );
  }

  Widget _facilityCard(Facility f) {
    final color = _typeColors[f.type]!;
    return Container(
      margin: const EdgeInsets.all(12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.12), blurRadius: 16, offset: const Offset(0, -4))],
      ),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Row(children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(_typeIcons[f.type], color: color, size: 26),
          ),
          const SizedBox(width: 14),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(f.name, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: kText)),
            const SizedBox(height: 2),
            Row(children: [
              const Icon(Icons.location_on_rounded, size: 13, color: kTextSub),
              const SizedBox(width: 4),
              Text(f.district, style: const TextStyle(fontSize: 12, color: kTextSub)),
            ]),
          ])),
          GestureDetector(
            onTap: () => setState(() => _activeFacility = null),
            child: Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: kBg,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.close_rounded, size: 18, color: kTextSub),
            ),
          ),
        ]),
        const SizedBox(height: 12),
        Row(children: [
          Expanded(child: _actionButton("Ko'rish", Icons.visibility_rounded, color)),
          const SizedBox(width: 10),
          Expanded(child: _actionButton('Muammo', Icons.warning_rounded, const Color(0xFFEF4444))),
        ]),
      ]),
    );
  }

  Widget _actionButton(String label, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
        Icon(icon, color: Colors.white, size: 16),
        const SizedBox(width: 6),
        Text(label, style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w700)),
      ]),
    );
  }
}
