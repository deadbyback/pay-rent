import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pay_rent/features/properties/data/address_locator.dart';
import 'package:pay_rent/features/properties/domain/found_address.dart';
import 'package:pay_rent/l10n/l10n.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:url_launcher/url_launcher.dart';

part 'address_map_screen.g.dart';

/// OpenStreetMap's own tile server. Its policy asks apps for a User-Agent
/// of their own, visible attribution, and no tiles beyond what is on
/// screen: no prefetching or offline areas.
const _tileUrl = 'https://tile.openstreetmap.org/{z}/{x}/{y}.png';
const _userAgent = 'PayRent (+https://github.com/deadbyback/pay-rent)';

/// The middle of Ukraine, shown until the phone's position is known.
const _ukraine = LatLng(48.38, 31.17);
const _countryZoom = 6.0;
const _houseZoom = 17.0;

/// A map with a pin fixed in the middle: the user moves the map until the
/// pin is on their home, then confirms. Opens at the phone's position when
/// it can be found. Pops the chosen [GeoPoint], or nothing.
class AddressMapScreen extends ConsumerStatefulWidget {
  const new({super.key});

  @override
  ConsumerState<AddressMapScreen> createState() => _AddressMapScreenState();
}

class _AddressMapScreenState extends ConsumerState<AddressMapScreen> {
  final _map = MapController();
  var _locating = false;
  var _ready = false;
  GeoPoint? _pendingFix;

  @override
  void initState() {
    super.initState();
    // The user opened the map to find their address: that tap is the
    // moment to ask for the location permission.
    WidgetsBinding.instance.addPostFrameCallback((_) => _locate());
  }

  @override
  void dispose() {
    _map.dispose();
    super.dispose();
  }

  Future<void> _locate() async {
    if (_locating) return;
    setState(() => _locating = true);
    final locator = ref.read(addressLocatorProvider);
    final result = await locator.locate();
    if (!mounted) return;
    setState(() => _locating = false);
    switch (result) {
      case Located(:final point):
        _moveTo(point);
      case NotLocated(:final failure):
        _explain(failure, locator);
    }
  }

  void _moveTo(GeoPoint point) {
    if (!_ready) {
      _pendingFix = point;
      return;
    }
    _map.move(LatLng(point.latitude, point.longitude), _houseZoom);
  }

  void _explain(LocateFailure failure, AddressLocator locator) {
    final l10n = context.l10n;
    final (text, settings) = switch (failure) {
      LocateFailure.serviceOff => (l10n.locateServiceOff, false),
      LocateFailure.denied => (l10n.locateDenied, null),
      LocateFailure.deniedForever => (l10n.locateDeniedForever, true),
      LocateFailure.unavailable => (l10n.locateUnavailable, null),
    };
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(text),
        action: settings == null
            ? null
            : SnackBarAction(
                label: l10n.locateOpenSettings,
                onPressed: () => locator.openSettings(app: settings),
              ),
      ),
    );
  }

  void _confirm() {
    final center = _map.camera.center;
    Navigator.of(context).pop(GeoPoint(center.latitude, center.longitude));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.addressMapTitle)),
      body: Stack(
        children: [
          FlutterMap(
            mapController: _map,
            options: MapOptions(
              initialCenter: _ukraine,
              initialZoom: _countryZoom,
              minZoom: 5,
              maxZoom: 19,
              interactionOptions: const InteractionOptions(
                flags: InteractiveFlag.all & ~InteractiveFlag.rotate,
              ),
              onMapReady: () {
                _ready = true;
                if (_pendingFix case final fix?) {
                  _pendingFix = null;
                  _moveTo(fix);
                }
              },
            ),
            children: [
              ref.watch(addressMapTilesProvider),
              SimpleAttributionWidget(
                source: const Text('OpenStreetMap contributors'),
                onTap: () => launchUrl(
                  Uri.parse('https://www.openstreetmap.org/copyright'),
                  mode: LaunchMode.externalApplication,
                ),
              ),
            ],
          ),
          // The pin's tip marks the middle of the map.
          IgnorePointer(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.only(bottom: 48),
                child: Icon(
                  Symbols.location_on_rounded,
                  key: const Key('addressMap.pin'),
                  fill: 1,
                  size: 48,
                  color: theme.colorScheme.primary,
                ),
              ),
            ),
          ),
          Positioned(
            left: 16,
            right: 16,
            top: 16,
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Text(l10n.addressMapHint),
              ),
            ),
          ),
        ],
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      floatingActionButton: Padding(
        padding: const EdgeInsets.only(bottom: 72),
        child: FloatingActionButton(
          key: const Key('addressMap.locate'),
          tooltip: l10n.addressMapMyLocation,
          onPressed: _locating ? null : _locate,
          child: _locating
              ? const SizedBox.square(
                  dimension: 24,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Symbols.my_location_rounded),
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          child: FilledButton.icon(
            key: const Key('addressMap.confirm'),
            onPressed: _confirm,
            icon: const Icon(Symbols.check_rounded),
            label: Text(l10n.addressMapConfirm),
          ),
        ),
      ),
    );
  }
}

/// The map's tile layer; tests, which have no network, replace it.
@riverpod
Widget addressMapTiles(Ref ref) => TileLayer(
  urlTemplate: _tileUrl,
  userAgentPackageName: 'app.payrent',
  tileProvider: NetworkTileProvider(headers: {'User-Agent': _userAgent}),
);
