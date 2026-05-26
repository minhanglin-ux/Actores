import 'package:get/get.dart';
import 'package:movies/screens/nuevo/home_screen_actors.dart';
import 'package:movies/screens/nuevo/actor_search_screen.dart';
import 'package:movies/screens/nuevo/favorite_actors_screen.dart';

// La app ahora es completamente de actores.
// Se usan las tres pantallas nuevas (carpeta nuevo/) en lugar de las originales.
class BottomNavigatorController extends GetxController {
  var screens = [
    HomeScreenActors(),
    const ActorSearchScreen(),
    const FavoriteActorsScreen(),
  ];
  var index = 0.obs;
  void setIndex(indx) => index.value = indx;
}
