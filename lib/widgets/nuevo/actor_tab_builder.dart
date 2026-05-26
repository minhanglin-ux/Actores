// Widget que construye la cuadrícula de actores para cada pestaña
// Basado en MoviesMinhang - nuevo widget para actores, no modifica tab_builder.dart

import 'package:fade_shimmer/fade_shimmer.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:movies/api/api.dart';
import 'package:movies/models/nuevo/person.dart';
import 'package:movies/screens/nuevo/person_detail_screen.dart';

/// Cuadrícula de actores cargada de forma asíncrona.
/// Permite filtrar por departamento (Acting, Directing, Production, etc.).
class ActorTabBuilder extends StatelessWidget {
  const ActorTabBuilder({
    required this.future,
    this.departmentFilter,
    super.key,
  });

  /// Future que devuelve la lista de actores a mostrar
  final Future<List<Person>?> future;

  /// Filtro opcional por departamento (ej. 'Acting', 'Directing', 'Production')
  final String? departmentFilter;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 12.0, left: 12.0, right: 12.0),
      child: FutureBuilder<List<Person>?>(
        future: future,
        builder: (context, snapshot) {
          // Muestra indicador de carga mientras espera los datos
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final source = snapshot.data ?? [];

          // Aplica el filtro de departamento si se especificó
          final items = (departmentFilter == null)
              ? source.take(6).toList()
              : source
                  .where((p) =>
                      p.knownForDepartment.toLowerCase() ==
                      departmentFilter!.toLowerCase())
                  .take(6)
                  .toList();

          if (items.isEmpty) {
            return const Center(
              child: Text('No actors available in this category'),
            );
          }

          // Cuadrícula 3x2 de actores
          return GridView.builder(
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              crossAxisSpacing: 15.0,
              mainAxisSpacing: 15.0,
              childAspectRatio: 0.6,
            ),
            itemCount: items.length,
            itemBuilder: (context, index) => GestureDetector(
              onTap: () => Get.to(PersonDetailScreen(person: items[index])),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: items[index].profilePath.isNotEmpty
                    ? Image.network(
                        '${Api.imageBaseUrl}${items[index].profilePath}',
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) =>
                            const Icon(Icons.person),
                        loadingBuilder: (_, __, ___) {
                          // ignore: no_wildcard_variable_uses
                          if (___ == null) return __;
                          return const FadeShimmer(
                            width: 180,
                            height: 250,
                            highlightColor: Color(0xff22272f),
                            baseColor: Color(0xff20252d),
                          );
                        },
                      )
                    : Container(
                        color: const Color(0xFF3A3F47),
                        child: const Center(
                          child: Icon(Icons.person, size: 52),
                        ),
                      ),
              ),
            ),
          );
        },
      ),
    );
  }
}
