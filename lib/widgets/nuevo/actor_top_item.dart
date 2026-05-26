// Widget que muestra la foto de un actor en el carrusel horizontal superior
// Basado en MoviesMinhang - nuevo widget para actores, no modifica top_rated_item.dart

import 'package:fade_shimmer/fade_shimmer.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:movies/api/api.dart';
import 'package:movies/models/nuevo/person.dart';
import 'package:movies/screens/nuevo/person_detail_screen.dart';
import 'package:movies/widgets/index_number.dart';

/// Elemento del carrusel horizontal que muestra la foto y el número de ranking
/// de un actor. Al pulsar navega a la pantalla de detalle del actor.
class ActorTopItem extends StatelessWidget {
  const ActorTopItem({
    super.key,
    required this.actor,
    required this.index,
  });

  /// El actor a mostrar
  final Person actor;

  /// Posición en el ranking (se muestra sobre la imagen)
  final int index;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Imagen del actor con navegación al detalle
        GestureDetector(
          onTap: () => Get.to(PersonDetailScreen(person: actor)),
          child: Container(
            margin: const EdgeInsets.only(left: 12),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: actor.profilePath.isNotEmpty
                  ? Image.network(
                      Api.imageBaseUrl + actor.profilePath,
                      fit: BoxFit.cover,
                      height: 250,
                      width: 180,
                      errorBuilder: (_, __, ___) => const Icon(
                        Icons.person,
                        size: 120,
                      ),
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
                  : const SizedBox(
                      height: 250,
                      width: 180,
                      child: Icon(Icons.person, size: 120),
                    ),
            ),
          ),
        ),
        // Número de ranking superpuesto en la esquina inferior izquierda
        Align(
          alignment: Alignment.bottomLeft,
          child: IndexNumber(number: index),
        ),
      ],
    );
  }
}
