// Nuevo controlador para actores/personas
// Basado en MoviesMinhang - gestiona la lista de actores populares y favoritos

import 'package:get/get.dart';
import 'package:movies/api/api_service.dart';
import 'package:movies/models/nuevo/person.dart';

/// Controlador GetX que gestiona el estado de los actores:
/// - Carga los actores populares desde la API al inicializar
/// - Permite añadir/quitar actores de favoritos
class PersonController extends GetxController {
  /// Indica si se están cargando datos de la API
  var isLoading = false.obs;

  /// Lista observable de actores populares obtenidos de TMDB
  var popularActors = <Person>[].obs;

  /// Lista observable de actores marcados como favoritos por el usuario
  var favoriteActors = <Person>[].obs;

  @override
  void onInit() async {
    isLoading.value = true;
    // Carga los actores populares al inicializar el controlador
    popularActors.value = (await ApiService.getPopularActors()) ?? [];
    isLoading.value = false;
    super.onInit();
  }

  /// Obtiene los detalles completos de un actor (biografía, cumpleaños, etc.)
  Future<Person?> getActorDetails(int personId) async {
    return ApiService.getActorDetails(personId);
  }

  /// Comprueba si un actor está en la lista de favoritos
  bool isInFavorites(Person actor) {
    return favoriteActors.any((a) => a.id == actor.id);
  }

  /// Añade o quita un actor de la lista de favoritos (toggle)
  void addToFavorites(Person actor) {
    if (favoriteActors.any((a) => a.id == actor.id)) {
      favoriteActors.removeWhere((a) => a.id == actor.id);
      Get.snackbar(
        'Success',
        'removed from favorites',
        snackPosition: SnackPosition.BOTTOM,
        animationDuration: const Duration(milliseconds: 500),
        duration: const Duration(milliseconds: 500),
      );
    } else {
      favoriteActors.add(actor);
      Get.snackbar(
        'Success',
        'added to favorites',
        snackPosition: SnackPosition.BOTTOM,
        animationDuration: const Duration(milliseconds: 500),
        duration: const Duration(milliseconds: 500),
      );
    }
  }
}
