// A stand-in for the Google Maps platform in widget tests: there is no real map
// view there. It draws an empty box where the map would be, keeps the markers,
// lines and circles the app gives it, and lets a test move the camera the way a
// finger would.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show PlatformViewCreatedCallback;
import 'package:flutter_test/flutter_test.dart' show addTearDown;
import 'package:google_maps_flutter_platform_interface/google_maps_flutter_platform_interface.dart';

class FakeGoogleMaps extends GoogleMapsFlutterPlatform {
  FakeGoogleMaps();

  /// Installs a fresh fake for one test and puts the old platform back after.
  static FakeGoogleMaps install() {
    final GoogleMapsFlutterPlatform previous = GoogleMapsFlutterPlatform.instance;
    final FakeGoogleMaps fake = FakeGoogleMaps();
    GoogleMapsFlutterPlatform.instance = fake;
    addTearDown(() => GoogleMapsFlutterPlatform.instance = previous);
    return fake;
  }

  final Map<MarkerId, Marker> markers = {};
  final Map<PolylineId, Polyline> polylines = {};
  final Map<CircleId, Circle> circles = {};
  final List<CameraUpdate> cameraUpdates = [];

  final StreamController<CameraMoveEvent> _move = StreamController<CameraMoveEvent>.broadcast();
  final StreamController<CameraIdleEvent> _idle = StreamController<CameraIdleEvent>.broadcast();
  final StreamController<CameraMoveStartedEvent> _moveStarted = StreamController<CameraMoveStartedEvent>.broadcast();

  int? _mapId;

  /// How many map views are on screen now.
  int mapsShown = 0;

  /// The camera comes to rest at [target], as after a drag.
  void moveCameraTo(LatLng target, {double zoom = 11}) {
    final int? id = _mapId;
    if (id == null) return;
    _moveStarted.add(CameraMoveStartedEvent(id));
    _move.add(CameraMoveEvent(id, CameraPosition(target: target, zoom: zoom)));
    _idle.add(CameraIdleEvent(id));
  }

  static void _apply<T extends MapsObject<T>>(Map<MapsObjectId<T>, T> into, MapsObjectUpdates<T> updates) {
    for (final MapsObjectId<T> id in updates.objectIdsToRemove) {
      into.remove(id);
    }
    for (final T object in [...updates.objectsToAdd, ...updates.objectsToChange]) {
      into[object.mapsId] = object;
    }
  }

  @override
  Widget buildViewWithConfiguration(
    int creationId,
    PlatformViewCreatedCallback onPlatformViewCreated, {
    required MapWidgetConfiguration widgetConfiguration,
    MapConfiguration mapConfiguration = const MapConfiguration(),
    MapObjects mapObjects = const MapObjects(),
  }) {
    _mapId = creationId;
    markers
      ..clear()
      ..addAll({for (final Marker m in mapObjects.markers) m.markerId: m});
    polylines
      ..clear()
      ..addAll({for (final Polyline p in mapObjects.polylines) p.polylineId: p});
    circles
      ..clear()
      ..addAll({for (final Circle c in mapObjects.circles) c.circleId: c});
    return _FakeMapView(
      onCreated: () => onPlatformViewCreated(creationId),
      onShown: () => mapsShown++,
      onGone: () => mapsShown--,
    );
  }

  @override
  Future<void> init(int mapId) async {}

  @override
  Future<void> updateMapConfiguration(MapConfiguration configuration, {required int mapId}) async {}

  @override
  Future<void> updateMarkers(MarkerUpdates markerUpdates, {required int mapId}) async =>
      _apply<Marker>(markers.cast(), markerUpdates);

  @override
  Future<void> updatePolylines(PolylineUpdates polylineUpdates, {required int mapId}) async =>
      _apply<Polyline>(polylines.cast(), polylineUpdates);

  @override
  Future<void> updateCircles(CircleUpdates circleUpdates, {required int mapId}) async =>
      _apply<Circle>(circles.cast(), circleUpdates);

  @override
  Future<void> updatePolygons(PolygonUpdates polygonUpdates, {required int mapId}) async {}

  @override
  Future<void> updateHeatmaps(HeatmapUpdates heatmapUpdates, {required int mapId}) async {}

  @override
  Future<void> updateTileOverlays({required Set<TileOverlay> newTileOverlays, required int mapId}) async {}

  @override
  Future<void> updateClusterManagers(ClusterManagerUpdates clusterManagerUpdates, {required int mapId}) async {}

  @override
  Future<void> updateGroundOverlays(GroundOverlayUpdates groundOverlayUpdates, {required int mapId}) async {}

  @override
  Future<void> animateCamera(CameraUpdate cameraUpdate, {required int mapId}) async => cameraUpdates.add(cameraUpdate);

  @override
  Future<void> animateCameraWithConfiguration(
    CameraUpdate cameraUpdate,
    CameraUpdateAnimationConfiguration configuration, {
    required int mapId,
  }) async =>
      cameraUpdates.add(cameraUpdate);

  @override
  Future<void> moveCamera(CameraUpdate cameraUpdate, {required int mapId}) async => cameraUpdates.add(cameraUpdate);

  @override
  Stream<CameraMoveStartedEvent> onCameraMoveStarted({required int mapId}) => _moveStarted.stream;

  @override
  Stream<CameraMoveEvent> onCameraMove({required int mapId}) => _move.stream;

  @override
  Stream<CameraIdleEvent> onCameraIdle({required int mapId}) => _idle.stream;

  @override
  Stream<MarkerTapEvent> onMarkerTap({required int mapId}) => const Stream.empty();
  @override
  Stream<InfoWindowTapEvent> onInfoWindowTap({required int mapId}) => const Stream.empty();
  @override
  Stream<MarkerDragStartEvent> onMarkerDragStart({required int mapId}) => const Stream.empty();
  @override
  Stream<MarkerDragEvent> onMarkerDrag({required int mapId}) => const Stream.empty();
  @override
  Stream<MarkerDragEndEvent> onMarkerDragEnd({required int mapId}) => const Stream.empty();
  @override
  Stream<PolylineTapEvent> onPolylineTap({required int mapId}) => const Stream.empty();
  @override
  Stream<PolygonTapEvent> onPolygonTap({required int mapId}) => const Stream.empty();
  @override
  Stream<CircleTapEvent> onCircleTap({required int mapId}) => const Stream.empty();
  @override
  Stream<PointOfInterestTapEvent> onPointOfInterestTap({required int mapId}) => const Stream.empty();
  @override
  Stream<MapTapEvent> onTap({required int mapId}) => const Stream.empty();
  @override
  Stream<MapLongPressEvent> onLongPress({required int mapId}) => const Stream.empty();
  @override
  Stream<ClusterTapEvent> onClusterTap({required int mapId}) => const Stream.empty();
  @override
  Stream<GroundOverlayTapEvent> onGroundOverlayTap({required int mapId}) => const Stream.empty();

  @override
  void dispose({required int mapId}) {}
}

/// Where the map would be: an empty box that tells the map it was created.
class _FakeMapView extends StatefulWidget {
  const _FakeMapView({required this.onCreated, required this.onShown, required this.onGone});

  final VoidCallback onCreated;
  final VoidCallback onShown;
  final VoidCallback onGone;

  @override
  State<_FakeMapView> createState() => _FakeMapViewState();
}

class _FakeMapViewState extends State<_FakeMapView> {
  @override
  void initState() {
    super.initState();
    widget.onShown();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) widget.onCreated();
    });
  }

  @override
  void dispose() {
    widget.onGone();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      const ColoredBox(key: ValueKey('fake-google-map'), color: Color(0xFFE8E2D8), child: SizedBox.expand());
}
