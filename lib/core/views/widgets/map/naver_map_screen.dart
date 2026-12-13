import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_compass/flutter_compass.dart';
import 'package:flutter_naver_map/flutter_naver_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:jiburo_app/core/config/map_config.dart';
import 'package:jiburo_app/core/views/widgets/map/map_frame.dart';
import 'package:jiburo_app/core/views/widgets/map/my_location_marker.dart';
import 'package:jiburo_app/core/views/widgets/map/post_pin_marker.dart';
import 'package:jiburo_app/features/lost_post/dto/post_summary.dart';
import 'package:jiburo_app/features/lost_post/providers/location_state.dart';

/// 네이버 지도 화면 (직접 쓰지 않고 MapScreen을 통해 사용)
class NaverMapScreen extends StatefulWidget {
  final void Function() onTap;
  final void Function() onTapReset;
  final double floatingBottom;
  final bool hasPin;

  /// 지도에 표시할 게시글 마커
  final List<PostSummary> pins;

  /// 마커를 눌렀을 때 (게시글 ID)
  final void Function(String postId)? onPinTap;

  /// 지도 화면 영역이 바뀌었을 때 (이동·확대 후) 마커를 다시 불러오기 위한 알림
  final void Function(
    double minLat,
    double maxLat,
    double minLng,
    double maxLng,
  )?
  onViewportChanged;

  const NaverMapScreen({
    super.key,
    required this.onTap,
    required this.onTapReset,
    this.floatingBottom = 75,
    this.hasPin = false,
    this.pins = const [],
    this.onPinTap,
    this.onViewportChanged,
  });

  @override
  State<NaverMapScreen> createState() => _NaverMapScreenState();
}

class _NaverMapScreenState extends State<NaverMapScreen> {
  bool isMapReady = false;
  NaverMapController? mapController;
  NLatLng? myPos;
  NLatLng initialPos = NLatLng(
    LocationState.lat ?? 37.5665,
    LocationState.lng ?? 126.9780,
  );
  double _heading = 0;
  NMarker? myLocationMarker;

  // 게시글 마커 (게시글 ID → 지도에 그려진 마커)
  final Map<String, NMarker> _pinMarkers = {};
  NOverlayImage? _pinIcon;
  bool _syncingPins = false;
  bool _pinsDirty = false;
  Timer? _viewportDebounce;

  StreamSubscription? _positionStream;
  StreamSubscription? _compassStream;

  double _smoothHeading = 0; // 부드러운 값
  DateTime? _lastRotateTime;

  // 사용자가 손으로 지도를 움직이는 중인지 여부
  bool _isGesturing = false;

  // 저역통과 필터 (튀는 값 완화)
  double _lowPassFilter(
    double newValue,
    double oldValue, {
    double alpha = 0.05,
  }) {
    // 360도 경계 처리 (359 → 1 튀는 현상 방지)
    double diff = newValue - oldValue;
    if (diff > 180) diff -= 360;
    if (diff < -180) diff += 360;
    return (oldValue + alpha * diff) % 360;
  }

  Future<void> _initLocation() async {
    try {
      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
        ),
      );
      if (!mounted) return;
      final newPos = NLatLng(position.latitude, position.longitude);
      myPos = newPos;
      myLocationMarker?.setPosition(newPos);

      final cameraUpdate = NCameraUpdate.scrollAndZoomTo(target: newPos);
      await mapController?.updateCamera(cameraUpdate);
    } catch (_) {
      // 위치 권한이 없거나 GPS가 꺼진 경우: 현재 화면 유지
    }
  }

  /// 내 위치 마커 생성 (지도 준비 시 한 번만, 이후에는 위치와 각도만 변경)
  Future<void> _addMyLocation() async {
    final icon = await NOverlayImage.fromWidget(
      widget: const MyLocationMarker(),
      size: const Size(80, 80),
      context: context,
    );
    if (!mounted) return;
    final marker = NMarker(
      id: 'my_location',
      position: myPos ?? initialPos,
      icon: icon,
      anchor: const NPoint(0.5, 0.5),
      angle: _heading,
      isFlat: true, // 지도를 돌려도 실제 방향을 가리키도록 지도에 고정
    );
    myLocationMarker = marker;
    await mapController?.addOverlay(marker);
  }

  @override
  void didUpdateWidget(covariant NaverMapScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.pins, widget.pins)) _syncPins();
  }

  /// 현재 보이는 영역을 알려 마커를 다시 불러오게 함 (연속 이동은 0.4초 후 한 번만)
  void _notifyViewport() {
    _viewportDebounce?.cancel();
    _viewportDebounce = Timer(const Duration(milliseconds: 400), () async {
      final callback = widget.onViewportChanged;
      if (!mounted || callback == null || mapController == null) return;
      final bounds = await mapController!.getContentBounds();
      if (!mounted) return;
      callback(
        bounds.southLatitude,
        bounds.northLatitude,
        bounds.westLongitude,
        bounds.eastLongitude,
      );
    });
  }

  /// 목록과 지도 마커를 일치시킴: 사라진 건 지우고 새로 생긴 건 추가
  Future<void> _syncPins() async {
    if (mapController == null) return;
    if (_syncingPins) {
      _pinsDirty = true; // 진행 중이면 끝난 뒤 한 번 더
      return;
    }
    _syncingPins = true;
    try {
      do {
        _pinsDirty = false;
        final controller = mapController!;
        final wanted = {for (final p in widget.pins) p.id: p};

        for (final id in _pinMarkers.keys.toList()) {
          if (!wanted.containsKey(id)) {
            await controller.deleteOverlay(_pinMarkers.remove(id)!.info);
          }
        }
        if (!mounted) return;

        _pinIcon ??= await NOverlayImage.fromWidget(
          widget: const PostPinMarker(),
          size: const Size(48, 56),
          context: context,
        );

        for (final post in wanted.values) {
          final lat = post.latitude;
          final lng = post.longitude;
          if (_pinMarkers.containsKey(post.id) || lat == null || lng == null) {
            continue;
          }
          final marker = NMarker(
            id: 'pin_${post.id}',
            position: NLatLng(lat, lng),
            icon: _pinIcon,
            anchor: const NPoint(0.5, 1.0),
          )..setOnTapListener((_) => widget.onPinTap?.call(post.id));
          await controller.addOverlay(marker);
          _pinMarkers[post.id] = marker;
        }
      } while (_pinsDirty && mounted);
    } catch (e) {
      // 마커 표시 실패는 지도 사용을 막지 않음
      debugPrint('[네이버 지도] 마커 표시 실패: $e');
    } finally {
      _syncingPins = false;
    }
  }

  @override
  void initState() {
    super.initState();

    // GPS 실시간 스트림
    _positionStream =
        Geolocator.getPositionStream(
          locationSettings: const LocationSettings(
            accuracy: LocationAccuracy.high,
          ),
        ).listen(
          (position) {
            if (!mounted) return;
            final newPos = NLatLng(position.latitude, position.longitude);
            myPos = newPos;
            myLocationMarker?.setPosition(newPos);
          },
          // 위치 권한이 없거나 GPS가 꺼진 경우: 내 위치 갱신만 생략
          onError: (_) {},
        );

    _compassStream = FlutterCompass.events?.listen((event) {
      if (!mounted) return;
      double raw = event.heading ?? 0;

      // 200ms마다만 업데이트
      final now = DateTime.now();
      if (_lastRotateTime != null &&
          now.difference(_lastRotateTime!).inMilliseconds < 200) {
        return;
      }
      _lastRotateTime = now;
      _smoothHeading = _lowPassFilter(raw, _smoothHeading);
      if ((_smoothHeading - _heading).abs() < 2.0) return;

      _heading = _smoothHeading;
      myLocationMarker?.setAngle(_heading);
    });
  }

  @override
  void dispose() {
    _viewportDebounce?.cancel();
    _positionStream?.cancel();
    _compassStream?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: naverMapError,
      builder: (context, error, map) => MapFrame(
        isLoading: !isMapReady,
        error: error,
        hasPin: widget.hasPin,
        floatingBottom: widget.floatingBottom,
        onMyLocation: _initLocation,
        map: map!,
      ),
      child: AbsorbPointer(
        absorbing: !isMapReady,
        child: NaverMap(
          options: NaverMapViewOptions(
            initialCameraPosition: NCameraPosition(
              target: initialPos,
              zoom: 16,
            ),
            scaleBarEnable: false,
            // 네이버 로고가 하단 시트에 가려지지 않도록 올림 (로고 노출은 이용 조건)
            logoMargin: EdgeInsets.only(
              left: 12,
              bottom: widget.floatingBottom,
            ),
          ),

          onMapReady: (controller) async {
            mapController = controller;
            if (mounted) setState(() => isMapReady = true);

            // 현재 위치 추적
            _syncPins();
            await _addMyLocation();
            await _initLocation();
            _notifyViewport();
          },

          onCameraChange: (reason, animated) {
            // 이동 중 계속 호출되므로 손으로 움직이기 시작할 때 한 번만 알림
            if (reason == NCameraUpdateReason.gesture && !_isGesturing) {
              _isGesturing = true;
              widget.onTap.call();
            }
          },
          onCameraIdle: () {
            _notifyViewport();
            if (_isGesturing) {
              _isGesturing = false;
              widget.onTapReset.call();
            }
          },
        ),
      ),
    );
  }
}
