import 'package:flutter/material.dart';
import 'package:flutter_naver_map/flutter_naver_map.dart';
import 'package:jiburo_app/core/config/dev_flags.dart';
import 'package:jiburo_app/core/config/map_config.dart';
import 'package:jiburo_app/core/views/widgets/map/kakao_map_screen.dart';
import 'package:jiburo_app/core/views/widgets/map/map_notice.dart';
import 'package:jiburo_app/core/views/widgets/map/post_pin_marker.dart';
import 'package:kakao_map_sdk/kakao_map_sdk.dart';

const _pinSize = Size(48, 56);

/// 한 지점에 마커를 찍어 보여주는 작은 지도 (스크롤과 겹치지 않도록 조작 불가)
class SpotMap extends StatefulWidget {
  final double lat;
  final double lng;
  const SpotMap({super.key, required this.lat, required this.lng});

  @override
  State<SpotMap> createState() => _SpotMapState();
}

class _SpotMapState extends State<SpotMap> {
  String? _kakaoError;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: 160,
      clipBehavior: Clip.hardEdge,
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(10)),
      child: IgnorePointer(
        child: isEmulator
            ? const MapNotice.emulator()
            : switch (mapProvider) {
                MapProvider.naver => ValueListenableBuilder(
                  valueListenable: naverMapError,
                  builder: (context, error, map) => _withError(map!, error),
                  child: _naver(),
                ),
                MapProvider.kakao => _withError(_kakao(), _kakaoError),
              },
      ),
    );
  }

  Widget _withError(Widget map, String? error) => Stack(
    fit: StackFit.expand,
    children: [map, if (error != null) MapNotice.failed(error)],
  );

  Widget _naver() {
    final position = NLatLng(widget.lat, widget.lng);
    return NaverMap(
      options: NaverMapViewOptions(
        initialCameraPosition: NCameraPosition(target: position, zoom: 16),
        scaleBarEnable: false,
      ),
      onMapReady: (controller) async {
        if (!mounted) return;
        final icon = await NOverlayImage.fromWidget(
          widget: const PostPinMarker(),
          size: _pinSize,
          context: context,
        );
        if (!mounted) return;
        await controller.addOverlay(
          NMarker(id: 'spot', position: position, icon: icon),
        );
      },
    );
  }

  Widget _kakao() {
    final position = LatLng(widget.lat, widget.lng);
    return KakaoMap(
      option: KakaoMapOption(position: position, zoomLevel: 16),
      onMapError: (error) {
        final message = kakaoMapErrorMessage(error);
        if (message == null || !mounted) return;
        setState(() => _kakaoError = message);
      },
      onMapReady: (controller) async {
        await controller.labelLayer.addPoi(
          position,
          style: PoiStyle(
            icon: await KImage.fromWidget(const PostPinMarker(), _pinSize),
            anchor: KPoint(0.5, 1.0),
          ),
        );
      },
    );
  }
}
