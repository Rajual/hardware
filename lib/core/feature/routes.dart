import 'component_id.dart';

const String homePath = '/';
const String permissionsPath = '/permissions';
const String theoryPathBase = '/theory';

/// Ruta de la demo de [id].
String demoPath(ComponentId id) => '/demo/${id.name}';

/// Ruta de la teoría, opcionalmente desplazada al tema [topicId].
String theoryPath([String? topicId]) =>
    topicId == null ? theoryPathBase : '$theoryPathBase?topic=$topicId';
