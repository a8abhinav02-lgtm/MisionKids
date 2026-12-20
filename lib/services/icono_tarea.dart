import 'package:flutter/material.dart';

/// Iconos que la app puede asignar a una tarea.
///
/// Cada tarea guarda solo el código numérico del icono (`iconoCodePoint`).
/// Para mostrarlo, se busca en esta lista de constantes. Así Flutter sabe
/// exactamente qué iconos usa la app y puede reducir el tamaño de la fuente
/// de iconos al compilar la versión de release.
///
/// Si un código no está en la lista (por ejemplo, un icono que ya no se usa),
/// se muestra el icono por defecto en lugar de fallar.
const List<IconData> _iconosTarea = [
  // Iconos del selector de tareas
  Icons.cleaning_services,
  Icons.checkroom,
  Icons.local_dining,
  Icons.piano,
  Icons.menu_book,
  Icons.backpack,
  Icons.bed,
  Icons.school,
  Icons.pets,
  Icons.sports_soccer,
  Icons.computer,
  Icons.star,
  Icons.directions_bike,
  Icons.pool,
  Icons.bathtub,
  Icons.toys,
  Icons.roller_skating,
  Icons.directions_run,
  // Iconos de plantillas y de sanciones
  Icons.apple,
  Icons.bedtime,
  Icons.warning_amber_rounded,
  Icons.task_alt,
];

final Map<int, IconData> _iconosPorCodigo = {
  for (final icono in _iconosTarea) icono.codePoint: icono,
};

/// Devuelve el icono constante correspondiente al código guardado en la tarea.
IconData iconoTareaDesdeCodigo(int codePoint) {
  return _iconosPorCodigo[codePoint] ?? Icons.task_alt;
}
