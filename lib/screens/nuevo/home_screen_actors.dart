// Pantalla principal de actores (pestaña "Actors" de la barra de navegación)
// Nuevo archivo - no modifica home_screen.dart original (que muestra películas)

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:movies/api/api_service.dart';
import 'package:movies/controllers/nuevo/person_controller.dart';
import 'package:movies/widgets/nuevo/actor_tab_builder.dart';
import 'package:movies/widgets/nuevo/actor_top_item.dart';

/// Pantalla de actores populares.
/// Muestra un carrusel horizontal con los actores más populares
/// y una cuadrícula filtrada por departamento (All, Acting, Directing, Production).
class HomeScreenActors extends StatelessWidget {
  HomeScreenActors({super.key});

  // PersonController registrado globalmente para compartir el estado con
  // la pantalla de detalle (PersonDetailScreen)
  final PersonController controller = Get.isRegistered<PersonController>()
      ? Get.find<PersonController>()
      : Get.put(PersonController());

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 42),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            // ── Título de la sección ──
            const Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Popular Actors',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 24,
                ),
              ),
            ),
            const SizedBox(height: 24),

            // ── Carrusel horizontal con los actores más populares ──
            // Mientras carga muestra un CircularProgressIndicator
            Obx(
              () => controller.isLoading.value
                  ? const CircularProgressIndicator()
                  : SizedBox(
                      height: 300,
                      child: ListView.separated(
                        itemCount: controller.popularActors.length,
                        shrinkWrap: true,
                        scrollDirection: Axis.horizontal,
                        separatorBuilder: (_, __) =>
                            const SizedBox(width: 24),
                        itemBuilder: (_, index) => ActorTopItem(
                          actor: controller.popularActors[index],
                          index: index + 1,
                        ),
                      ),
                    ),
            ),

            // ── Pestañas de filtro por departamento ──
            DefaultTabController(
              length: 4,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const TabBar(
                    indicatorWeight: 3,
                    indicatorColor: Color(0xFF3A3F47),
                    labelStyle: TextStyle(fontSize: 11.0),
                    tabs: [
                      Tab(text: 'All'),
                      Tab(text: 'Acting'),
                      Tab(text: 'Directing'),
                      Tab(text: 'Production'),
                    ],
                  ),
                  SizedBox(
                    height: 400,
                    child: TabBarView(
                      children: [
                        // Todos los actores populares
                        ActorTabBuilder(
                          future: ApiService.getPopularActors(),
                        ),
                        // Solo actores (Acting)
                        ActorTabBuilder(
                          future: ApiService.getPopularActors(),
                          departmentFilter: 'Acting',
                        ),
                        // Solo directores (Directing)
                        ActorTabBuilder(
                          future: ApiService.getPopularActors(),
                          departmentFilter: 'Directing',
                        ),
                        // Solo producción (Production)
                        ActorTabBuilder(
                          future: ApiService.getPopularActors(),
                          departmentFilter: 'Production',
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
