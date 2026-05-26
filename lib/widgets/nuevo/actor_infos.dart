// Widget de información del actor para las listas (nombre, popularidad, departamento)
// Basado en MoviesMinhang - nuevo widget para actores, no modifica infos.dart original

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:movies/models/nuevo/person.dart';

/// Muestra la información textual de un actor junto a su foto en las listas.
/// Incluye nombre, puntuación de popularidad, departamento y primera obra conocida.
class ActorInfos extends StatelessWidget {
  const ActorInfos({super.key, required this.actor});

  /// El actor cuya información se mostrará
  final Person actor;

  @override
  Widget build(BuildContext context) {
    // Obtiene el título de la obra más conocida del actor (o 'N/A' si no hay)
    final knownFor = actor.knownFor.isNotEmpty
        ? (actor.knownFor.first.title.isNotEmpty
            ? actor.knownFor.first.title
            : actor.knownFor.first.originalTitle)
        : 'N/A';

    return SizedBox(
      height: 180,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          // Nombre del actor (sin ancho fijo: el Expanded del padre controla el espacio)
          Text(
            actor.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w400,
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Puntuación de popularidad
              Row(
                children: [
                  SvgPicture.asset('assets/Star.svg'),
                  const SizedBox(width: 5),
                  Text(
                    actor.popularity.toStringAsFixed(1),
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w200,
                      color: Color(0xFFFF8700),
                    ),
                  ),
                ],
              ),
              // Departamento (Acting, Directing, etc.)
              Row(
                children: [
                  const Icon(Icons.work_outline, size: 15),
                  const SizedBox(width: 5),
                  Text(
                    actor.knownForDepartment.isEmpty
                        ? 'Unknown department'
                        : actor.knownForDepartment,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w200,
                    ),
                  ),
                ],
              ),
              // Obra más conocida
              Row(
                children: [
                  const Icon(Icons.movie_creation_outlined, size: 15),
                  const SizedBox(width: 5),
                  SizedBox(
                    width: 170,
                    child: Text(
                      knownFor,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w200,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}
