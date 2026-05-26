// Pantalla de detalle de un actor/actriz
// Basado en MoviesMinhang - nueva pantalla que no modifica details_screen.dart original

import 'package:fade_shimmer/fade_shimmer.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:movies/api/api.dart';
import 'package:movies/api/api_service.dart';
import 'package:movies/controllers/nuevo/person_controller.dart';
import 'package:movies/models/movie.dart';
import 'package:movies/models/nuevo/person.dart';
import 'package:movies/screens/details_screen.dart';

/// Pantalla de detalle de un actor/actriz.
/// Muestra su foto, nombre, popularidad, cumpleaños y lugar de nacimiento.
/// Contiene dos pestañas: "About Actor" (biografía) y "Movies" (filmografía).
class PersonDetailScreen extends StatelessWidget {
  final Person person;

  // Busca el controlador ya registrado en lugar de crear uno nuevo
  final PersonController personController = Get.find<PersonController>();

  PersonDetailScreen({super.key, required this.person});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: FutureBuilder<Person?>(
        // Carga los detalles completos del actor (biografía, cumpleaños, etc.)
        future: personController.getActorDetails(person.id),
        builder: (context, snapshot) {
          // Usa el objeto person básico mientras carga los detalles completos
          final personDetails = snapshot.data ?? person;
          return SafeArea(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  // ── Barra superior con botón de retroceso, título y favorito ──
                  Padding(
                    padding:
                        const EdgeInsets.only(left: 24, right: 24, top: 34),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        IconButton(
                          tooltip: 'Back',
                          onPressed: () => Get.back(),
                          icon: const Icon(
                            Icons.arrow_back_ios,
                            color: Colors.white,
                          ),
                        ),
                        const Text(
                          'Actor detail',
                          style: TextStyle(
                            fontWeight: FontWeight.w400,
                            fontSize: 24,
                          ),
                        ),
                        // Botón de favorito reactivo
                        Obx(
                          () => IconButton(
                            icon: Icon(
                              personController.isInFavorites(person)
                                  ? Icons.favorite
                                  : Icons.favorite_border,
                              color: Colors.white,
                              size: 30,
                            ),
                            onPressed: () =>
                                personController.addToFavorites(person),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 40),

                  // ── Sección de imagen, nombre y popularidad ──
                  SizedBox(
                    height: 330,
                    child: Stack(
                      children: [
                        // Foto de portada del actor
                        ClipRRect(
                          borderRadius: const BorderRadius.only(
                            bottomLeft: Radius.circular(16),
                            bottomRight: Radius.circular(16),
                          ),
                          child: person.profilePath.isNotEmpty
                              ? Image.network(
                                  Api.imageBaseUrl + person.profilePath,
                                  width: Get.width,
                                  height: 250,
                                  fit: BoxFit.cover,
                                  loadingBuilder: (_, __, ___) {
                                    // ignore: no_wildcard_variable_uses
                                    if (___ == null) return __;
                                    return FadeShimmer(
                                      width: Get.width,
                                      height: 250,
                                      highlightColor: const Color(0xff22272f),
                                      baseColor: const Color(0xff20252d),
                                    );
                                  },
                                  errorBuilder: (_, __, ___) => const Align(
                                    alignment: Alignment.center,
                                    child: Icon(Icons.person, size: 200),
                                  ),
                                )
                              : const SizedBox(
                                  width: double.infinity,
                                  height: 250,
                                  child: Icon(Icons.person, size: 200),
                                ),
                        ),
                        // Nombre del actor superpuesto sobre la imagen
                        Positioned(
                          top: 255,
                          left: 30,
                          child: SizedBox(
                            width: Get.width - 60,
                            child: Text(
                              person.name,
                              style: const TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ),
                        // Badge de popularidad en la esquina superior derecha
                        Positioned(
                          top: 200,
                          right: 30,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(16),
                              color: const Color.fromRGBO(37, 40, 54, 0.52),
                            ),
                            child: Row(
                              children: [
                                SvgPicture.asset('assets/Star.svg'),
                                const SizedBox(width: 5),
                                Text(
                                  person.popularity.toStringAsFixed(1),
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w400,
                                    color: Color(0xFFFF8700),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 25),

                  // ── Cumpleaños y lugar de nacimiento ──
                  Opacity(
                    opacity: .6,
                    child: SizedBox(
                      width: Get.width / 1.3,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            personDetails.birthday.isEmpty
                                ? 'Birthday: Unknown'
                                : 'Birthday: ${personDetails.birthday}',
                            style: const TextStyle(
                              fontWeight: FontWeight.w400,
                              fontSize: 10,
                            ),
                          ),
                          const Text('|'),
                          Expanded(
                            child: Text(
                              personDetails.placeOfBirth.isEmpty
                                  ? 'Birthplace: Unknown'
                                  : personDetails.placeOfBirth,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              textAlign: TextAlign.right,
                              style: const TextStyle(
                                fontWeight: FontWeight.w400,
                                fontSize: 10,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  // ── Pestañas: Biografía y Filmografía ──
                  Padding(
                    padding: const EdgeInsets.all(24),
                    child: DefaultTabController(
                      length: 2,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const TabBar(
                            indicatorWeight: 4,
                            indicatorSize: TabBarIndicatorSize.label,
                            indicatorColor: Color(0xFF3A3F47),
                            tabs: [
                              Tab(text: 'About Actor'),
                              Tab(text: 'Movies'),
                            ],
                          ),
                          SizedBox(
                            height: 430,
                            child: TabBarView(
                              children: [
                                // ── Pestaña "About Actor" ──
                                Container(
                                  margin: const EdgeInsets.only(top: 20),
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 10),
                                  child: Text(
                                    personDetails.biography.isEmpty
                                        ? 'No biography available for this person.'
                                        : personDetails.biography,
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w300,
                                    ),
                                  ),
                                ),

                                // ── Pestaña "Movies" ──
                                FutureBuilder<List<Movie>?>(
                                  // Carga los créditos de películas del actor
                                  future:
                                      ApiService.getActorMovies(person.id),
                                  builder: (_, snapshot) {
                                    if (!snapshot.hasData) {
                                      return const Center(
                                        child: CircularProgressIndicator(),
                                      );
                                    }
                                    final movies = snapshot.data ?? [];
                                    if (movies.isEmpty) {
                                      return const Center(
                                        child:
                                            Text('No movie credits found'),
                                      );
                                    }
                                    // Lista de películas con poster y acceso al detalle
                                    return ListView.separated(
                                      itemCount: movies.length,
                                      separatorBuilder: (_, __) =>
                                          const SizedBox(height: 16),
                                      itemBuilder: (_, index) {
                                        final movie = movies[index];
                                        return GestureDetector(
                                          onTap: () => Get.to(
                                            DetailsScreen(movie: movie),
                                          ),
                                          child: Row(
                                            children: [
                                              // Póster de la película
                                              ClipRRect(
                                                borderRadius:
                                                    BorderRadius.circular(
                                                        16),
                                                child: movie.posterPath
                                                        .isNotEmpty
                                                    ? Image.network(
                                                        Api.imageBaseUrl +
                                                            movie.posterPath,
                                                        height: 180,
                                                        width: 120,
                                                        fit: BoxFit.cover,
                                                        errorBuilder: (_,
                                                                __,
                                                                ___) =>
                                                            const Icon(
                                                          Icons.broken_image,
                                                          size: 120,
                                                        ),
                                                        loadingBuilder:
                                                            (_, __, ___) {
                                                          // ignore: no_wildcard_variable_uses
                                                          if (___ == null) {
                                                            return __;
                                                          }
                                                          return const FadeShimmer(
                                                            width: 120,
                                                            height: 180,
                                                            highlightColor:
                                                                Color(
                                                                    0xff22272f),
                                                            baseColor: Color(
                                                                0xff20252d),
                                                          );
                                                        },
                                                      )
                                                    : const SizedBox(
                                                        height: 180,
                                                        width: 120,
                                                        child: Icon(
                                                            Icons
                                                                .broken_image),
                                                      ),
                                              ),
                                              const SizedBox(width: 20),
                                              // Expanded evita overflow con títulos largos
                                              Expanded(child: _MovieInfo(movie: movie)),
                                            ],
                                          ),
                                        );
                                      },
                                    );
                                  },
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Widget interno que muestra título y fecha de una película en la filmografía.
/// Se define aquí para evitar importar el widget Infos original (que requiere utils).
class _MovieInfo extends StatelessWidget {
  const _MovieInfo({required this.movie});
  final Movie movie;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          movie.title,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w400,
          ),
        ),
          const SizedBox(height: 8),
          Text(
            movie.releaseDate.isNotEmpty
                ? movie.releaseDate.split('-')[0]
                : 'Unknown year',
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w200,
              color: Color(0xFF67686D),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '⭐ ${movie.voteAverage == 0.0 ? "N/A" : movie.voteAverage.toStringAsFixed(1)}',
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w200,
              color: Color(0xFFFF8700),
            ),
          ),
        ],
    );
  }
}
