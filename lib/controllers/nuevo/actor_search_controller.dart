// Controlador de búsqueda de actores
// Nuevo archivo - no modifica el SearchController1 original (que busca películas)

import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import 'package:movies/api/api_service.dart';
import 'package:movies/models/nuevo/person.dart';

/// Controlador GetX que gestiona el estado de búsqueda de actores/personas.
/// Usa ApiService.searchActors() en lugar de getSearchedMovies().
class ActorSearchController extends GetxController {
  /// Controlador del campo de texto de búsqueda
  TextEditingController searchController = TextEditingController();

  /// Lista observable de actores encontrados
  var foundActors = <Person>[].obs;

  /// Indica si hay una búsqueda en curso
  var isLoading = false.obs;

  /// Ejecuta la búsqueda de actores por nombre en TMDB
  void search(String query) async {
    isLoading.value = true;
    foundActors.value = (await ApiService.searchActors(query)) ?? [];
    isLoading.value = false;
  }

  @override
  void onClose() {
    searchController.dispose();
    super.onClose();
  }
}
