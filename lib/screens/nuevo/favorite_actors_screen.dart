// Pantalla de actores favoritos guardados
// Nuevo archivo - sustituye WatchList (películas) en la navegación principal

import 'package:fade_shimmer/fade_shimmer.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:movies/api/api.dart';
import 'package:movies/controllers/bottom_navigator_controller.dart';
import 'package:movies/controllers/nuevo/person_controller.dart';
import 'package:movies/screens/nuevo/person_detail_screen.dart';
import 'package:movies/widgets/nuevo/actor_infos.dart';

/// Pantalla de actores favoritos guardados por el usuario.
/// Muestra la lista de actores añadidos como favoritos desde PersonDetailScreen.
class FavoriteActorsScreen extends StatelessWidget {
  const FavoriteActorsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final PersonController personCtrl = Get.find<PersonController>();

      return SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(34.0),
          child: Column(
            children: [
              // ── Barra superior ──
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  IconButton(
                    tooltip: 'Back to home',
                    onPressed: () =>
                        Get.find<BottomNavigatorController>().setIndex(0),
                    icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
                  ),
                  const Text(
                    'Favorites',
                    style: TextStyle(fontWeight: FontWeight.w400, fontSize: 24),
                  ),
                  const SizedBox(width: 33, height: 33),
                ],
              ),
              const SizedBox(height: 30),

              // ── Lista de actores favoritos o estado vacío ──
              if (personCtrl.favoriteActors.isNotEmpty)
                ...personCtrl.favoriteActors.map(
                  (actor) => Column(
                    children: [
                      GestureDetector(
                        onTap: () =>
                            Get.to(PersonDetailScreen(person: actor)),
                        child: Row(
                          children: [
                            // Foto del actor favorito
                            ClipRRect(
                              borderRadius: BorderRadius.circular(16),
                              child: actor.profilePath.isNotEmpty
                                  ? Image.network(
                                      Api.imageBaseUrl + actor.profilePath,
                                      height: 180,
                                      width: 100,
                                      fit: BoxFit.cover,
                                      errorBuilder: (_, __, ___) => const Icon(
                                        Icons.person,
                                        size: 80,
                                      ),
                                      loadingBuilder: (_, __, ___) {
                                        // ignore: no_wildcard_variable_uses
                                        if (___ == null) return __;
                                        return const FadeShimmer(
                                          width: 100,
                                          height: 180,
                                          highlightColor: Color(0xff22272f),
                                          baseColor: Color(0xff20252d),
                                        );
                                      },
                                    )
                                  : const SizedBox(
                                      height: 180,
                                      width: 100,
                                      child: Icon(Icons.person, size: 80),
                                    ),
                            ),
                            const SizedBox(width: 5),
                            // Información del actor
                            Expanded(child: ActorInfos(actor: actor)),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),
                    ],
                  ),
                ),

              // Estado vacío
              if (personCtrl.favoriteActors.isEmpty)
                const Column(
                  children: [
                    SizedBox(height: 200),
                    Icon(Icons.favorite_border, size: 60, color: Color(0xFF67686D)),
                    SizedBox(height: 16),
                    Text(
                      'No favorite actors yet',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w200,
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      'Tap the ♡ on an actor\'s detail page to save them here',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w200,
                        color: Color(0xFF67686D),
                      ),
                    ),
                  ],
                ),
            ],
          ),
        ),
      );
    });
  }
}
