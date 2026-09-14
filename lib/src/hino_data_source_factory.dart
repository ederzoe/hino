import 'hino_data_source.dart';
import 'hino_data_source_stub.dart'
    if (dart.library.io) 'hino_data_source_io.dart'
    if (dart.library.html) 'hino_data_source_web.dart';

HinoDataSource createHinoDataSource() => createPlatformHinoDataSource();
