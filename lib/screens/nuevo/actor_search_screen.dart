// Pantalla de búsqueda de actores
// Nuevo archivo - sustituye SearchScreen (películas) en la navegación principal

import 'package:fade_shimmer/fade_shimmer.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:movies/api/api.dart';
import 'package:movies/controllers/bottom_navigator_controller.dart';
import 'package:movies/controllers/nuevo/actor_search_controller.dart';
import 'package:movies/models/nuevo/person.dart';
import 'package:movies/screens/nuevo/person_detail_screen.dart';
import 'package:movies/widgets/nuevo/actor_infos.dart';

/// Pantalla de búsqueda de actores.
/// Permite buscar actores/actrices por nombre y navegar a su detalle.
class ActorSearchScreen extends StatelessWidget {
  const ActorSearchScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Registra el controlador de búsqueda de actores si no existe aún
    final ActorSearchController searchCtrl =
        Get.isRegistered<ActorSearchController>()
            ? Get.find<ActorSearchController>()
            : Get.put(ActorSearchController());

    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 34),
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
                  'Search',
                  style: TextStyle(fontWeight: FontWeight.w400, fontSize: 24),
                ),
                const Tooltip(
                  message: 'Search for an actor or actress by name',
                  triggerMode: TooltipTriggerMode.tap,
                  child: Icon(Icons.info_outline, color: Colors.white),
                ),
              ],
            ),
            const SizedBox(height: 40),

            // ── Campo de búsqueda ──
            TextField(
              controller: searchCtrl.searchController,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                suffixIcon: IconButton(
                  icon: Transform(
                    alignment: Alignment.center,
                    transform: Matrix4.rotationY(3.14),
                    child: SvgPicture.asset(
                      'assets/Search.svg',
                      width: 22,
                      height: 22,
                    ),
                  ),
                  onPressed: () {
                    final query = searchCtrl.searchController.text;
                    searchCtrl.searchController.text = '';
                    searchCtrl.search(query);
                    FocusManager.instance.primaryFocus?.unfocus();
                  },
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16.0),
                  borderSide: BorderSide.none,
                ),
                hintStyle: const TextStyle(
                  color: Color(0xFF67686D),
                  fontSize: 14,
                  fontWeight: FontWeight.normal,
                ),
                contentPadding: const EdgeInsets.only(
                    left: 16, right: 0, top: 0, bottom: 0),
                filled: true,
                fillColor: const Color(0xFF3A3F47),
                hintText: 'Search actors...',
              ),
              onSubmitted: (query) {
                searchCtrl.searchController.text = '';
                searchCtrl.search(query);
                FocusManager.instance.primaryFocus?.unfocus();
              },
            ),
            const SizedBox(height: 34),

            // ── Resultados ──
            Obx(() {
              if (searchCtrl.isLoading.value) {
                return const CircularProgressIndicator();
              }

              if (searchCtrl.foundActors.isEmpty) {
                // Estado vacío — instrucciones de búsqueda
                return SizedBox(
                  width: Get.width / 1.5,
                  child: Column(
                    children: [
                      const SizedBox(height: 120),
                      SvgPicture.asset(
                        'assets/no.svg',
                        height: 120,
                        width: 120,
                      ),
                      const SizedBox(height: 10),
                      const Text(
                        'Search for an actor or actress by name',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w500,
                          wordSpacing: 1,
                        ),
                      ),
                      const SizedBox(height: 10),
                      const Opacity(
                        opacity: .8,
                        child: Text(
                          'Type a name and press search',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w200,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }

              // Lista de resultados con foto y datos del actor
              return ListView.separated(
                itemCount: searchCtrl.foundActors.length,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                separatorBuilder: (_, __) => const SizedBox(height: 24),
                itemBuilder: (_, index) {
                  final Person actor = searchCtrl.foundActors[index];
                  return GestureDetector(
                    onTap: () => Get.to(PersonDetailScreen(person: actor)),
                    child: Row(

                      children: [
                        // Foto del actor
                        ClipRRect(
                          borderRadius: BorderRadius.circular(16),
                          child: actor.profilePath.isNotEmpty
                              ? Image.network(
                                  Api.imageBaseUrl + actor.profilePath,
                                  height: 180,
                                  width: 120,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, __, ___) => const Icon(
                                    Icons.person,
                                    size: 120,
                                  ),
                                  loadingBuilder: (_, __, ___) {
                                    // ignore: no_wildcard_variable_uses
                                    if (___ == null) return __;
                                    return const FadeShimmer(
                                      width: 120,
                                      height: 180,
                                      highlightColor: Color(0xff22272f),
                                      baseColor: Color(0xff20252d),
                                    );
                                  },
                                )
                              : const SizedBox(
                                  height: 180,
                                  width: 120,
                                  child: Icon(Icons.person, size: 80),
                                ),
                        ),
                        const SizedBox(width: 12),
                        // Expanded evita overflow: ocupa el espacio restante de la fila
                        Expanded(child: ActorInfos(actor: actor)),
                      ],
                    ),
                  );
                },
              );
            }),
          ],
        ),
      ),
    );
  }
}
