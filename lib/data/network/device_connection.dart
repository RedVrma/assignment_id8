import 'package:connectivity_plus/connectivity_plus.dart';
import '../../domain/visits.dart';

class DeviceConnection implements Connection {
  final _network = Connectivity();
  bool _available(List<ConnectivityResult> results) =>
      results.any((v) => v != ConnectivityResult.none);
  @override
  Future<bool> get online async =>
      _available(await _network.checkConnectivity());
  @override
  Stream<bool> get changes =>
      _network.onConnectivityChanged.map(_available).distinct();
}
