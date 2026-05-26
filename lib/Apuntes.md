# Documentació — App "Actors" (movies2526)

**Projecte:** Transformació de Movies-App → App d'Actors  
**Base:** Exemple de Yousssof "Movies-App" (Flutter + TMDB API)  
**Alumne:** <!-- el teu nom -->  
**GitHub:** <!-- enllaç al teu repositori -->

---

## 1. Anàlisi del codi original — Com es carreguen les pel·lícules

### 1.1 Estructura de la càrrega de dades

L'app original segueix aquest flux per obtenir i mostrar pel·lícules:

```
TMDB REST API
     │
     ▼
ApiService (http.get)
     │  jsonDecode(response.body)
     ▼
Movie.fromMap(map)   ← converteix JSON → objecte Dart
     │
     ▼
MoviesController (GetX)   ← gestiona l'estat (isLoading, llista)
     │  .obs  (observable)
     ▼
HomeScreen / TabBuilder   ← widgets reactius amb Obx(()=> ...)
```

### 1.2 Capes del projecte original

| Carpeta | Arxiu | Responsabilitat |
|---|---|---|
| `api/` | `api.dart` | Constants: `baseUrl`, `imageBaseUrl`, `apiKey` |
| `api/` | `api_end_points.dart` | Noms dels endpoints TMDB |
| `api/` | `api_service.dart` | Crida HTTP i parsejat del JSON |
| `models/` | `movie.dart` | Model de dades `Movie` amb `fromMap()` |
| `models/` | `review.dart` | Model de dades `Review` |
| `controllers/` | `movies_controller.dart` | GetX: carrega movies, watchlist |
| `controllers/` | `search_controller.dart` | GetX: cerca de movies |
| `controllers/` | `bottom_navigator_controller.dart` | GetX: control de pestanyes |
| `screens/` | `home_screen.dart` | Pantalla principal (carrusel + tabs) |
| `screens/` | `details_screen.dart` | Detall d'una pel·lícula |
| `screens/` | `search_screen.dart` | Cerca de pel·lícules |
| `screens/` | `watch_list_screen.dart` | Llista guardada |
| `widgets/` | `top_rated_item.dart` | Card del carrusel horitzontal |
| `widgets/` | `tab_builder.dart` | Graella de pel·lícules per pestanya |
| `widgets/` | `infos.dart` | Info textual (títol, gènere, any) |

### 1.3 Com funciona `ApiService.getTopRatedMovies()`

```dart
// 1. Construeix la URL amb la clau API
Uri.parse('${Api.baseUrl}movie/top_rated?api_key=${Api.apiKey}&language=en-US&page=1')

// 2. Petició HTTP GET (asíncrona)
http.Response response = await http.get(url);

// 3. Decodifica el JSON
var res = jsonDecode(response.body);
// res['results'] és una llista de mapes JSON

// 4. Converteix cada mapa a un objecte Movie
res['results'].skip(6).take(5).forEach(
  (m) => movies.add(Movie.fromMap(m)),
);
```

### 1.4 Com funciona `Movie.fromMap()`

```dart
factory Movie.fromMap(Map<String, dynamic> map) {
  return Movie(
    id:           map['id'] as int,
    title:        map['title'] ?? '',
    posterPath:   map['poster_path'] ?? '',
    backdropPath: map['backdrop_path'] ?? '',
    overview:     map['overview'] ?? '',
    releaseDate:  map['release_date'] ?? '',
    voteAverage:  map['vote_average']?.toDouble() ?? 0.0,
    genreIds:     List<int>.from(map['genre_ids'] ?? []),  // ?? [] evita crash
  );
}
```

El patró `?? ''` i `?? []` és essencial perquè TMDB pot retornar `null`
en alguns camps (especialment en el endpoint de crèdits d'actors).

### 1.5 Com funciona `MoviesController` (GetX)

```dart
class MoviesController extends GetxController {
  var isLoading = false.obs;          // observable booleà
  var mainTopRatedMovies = <Movie>[].obs;  // observable llista

  @override
  void onInit() async {
    isLoading.value = true;
    mainTopRatedMovies.value = (await ApiService.getTopRatedMovies())!;
    isLoading.value = false;
    super.onInit();
  }
}
```

- `.obs` fa que la variable sigui **reactiva**  
- `Obx(() => ...)` als widgets es reconstrueix automàticament quan canvia el valor  
- `Get.put(Controller())` registra el controlador; `Get.find<Controller>()` el recupera

---

## 2. Alta a la API de TMDB

1. Anar a [https://www.themoviedb.org/](https://www.themoviedb.org/) i crear un compte
2. Anar a **Settings → API → Create → Developer**
3. Copiar la clau **API Key (v3 auth)**
4. Posar-la a `lib/api/api.dart`:

```dart
class Api {
  static const baseUrl      = "https://api.themoviedb.org/3/";
  static const imageBaseUrl = "https://image.tmdb.org/t/p/original/";
  static const apiKey       = "9f9ac8ae339240fb5d6d73120a4b2827";  // ← la teva clau
}
```

**Endpoints nous que hem afegit:**

| Endpoint TMDB | URL | Per a |
|---|---|---|
| Actors populars | `GET /person/popular` | Llista principal |
| Detall actor | `GET /person/{id}` | Pàgina de detall |
| Cerca actors | `GET /search/person?query=...` | Pantalla de cerca |
| Filmografia | `GET /person/{id}/movie_credits` | Pestanya "Movies" del detall |

---

## 3. Modificacions realitzades

### 3.1 Principi de disseny — carpeta `nuevo/`

Per no modificar el codi original innecessàriament, **tots els arxius nous**
es troben dins d'una subcarpeta `nuevo/` a cada carpeta existent:

```
lib/
├── api/
│   ├── api.dart                    (original — sense canvis)
│   ├── api_end_points.dart         (original + 1 constant nova)
│   └── api_service.dart            (original + 4 mètodes nous al final)
├── models/
│   ├── movie.dart                  (original + fix null-safety genre_ids)
│   ├── review.dart                 (original — sense canvis)
│   └── nuevo/
│       └── person.dart             ← NOU: model Actor/Persona
├── controllers/
│   ├── movies_controller.dart      (original — sense canvis)
│   ├── search_controller.dart      (original — sense canvis)
│   ├── bottom_navigator_controller.dart  (modificat: 3 pantalles d'actors)
│   └── nuevo/
│       ├── person_controller.dart        ← NOU: GetX actors
│       └── actor_search_controller.dart  ← NOU: GetX cerca actors
├── screens/
│   ├── home_screen.dart            (original — sense canvis)
│   ├── details_screen.dart         (original — sense canvis)
│   ├── search_screen.dart          (original — sense canvis)
│   ├── watch_list_screen.dart      (original — sense canvis)
│   ├── main.dart                   (modificat: 3 pestanyes d'actors)
│   └── nuevo/
│       ├── home_screen_actors.dart       ← NOU: pantalla principal actors
│       ├── person_detail_screen.dart     ← NOU: detall d'actor
│       ├── actor_search_screen.dart      ← NOU: cerca d'actors
│       └── favorite_actors_screen.dart   ← NOU: actors guardats
└── widgets/
    ├── top_rated_item.dart         (original — sense canvis)
    ├── tab_builder.dart            (original — sense canvis)
    ├── infos.dart                  (original — sense canvis)
    ├── index_number.dart           (original — sense canvis)
    └── nuevo/
        ├── actor_top_item.dart           ← NOU: card carrusel actor
        ├── actor_tab_builder.dart        ← NOU: graella actors per pestanya
        └── actor_infos.dart             ← NOU: info textual actor
```

### 3.2 Nou model `Person` — `models/nuevo/person.dart`

```dart
class Person {
  bool   adult;
  int    gender;
  int    id;
  List<KnownFor> knownFor;       // obres pel·les que és conegut
  String knownForDepartment;     // "Acting", "Directing", etc.
  String name;
  double popularity;
  String profilePath;            // ruta de la foto (s'afegeix a imageBaseUrl)
  String biography;              // buit a la llista, ple al detall
  String birthday;
  String placeOfBirth;
  ...
}
```

Dos constructors factory:
- `Person.fromMap()` → per a la resposta de `/person/popular` (inclou `known_for`)
- `Person.fromDetailsMap()` → per a la resposta de `/person/{id}` (inclou `biography`)

### 3.3 Nous mètodes a `ApiService`

```dart
// Llista d'actors populars
static Future<List<Person>?> getPopularActors() async { ... }

// Detall complet d'un actor (biografia, aniversari, lloc de naixement)
static Future<Person?> getActorDetails(int personId) async { ... }

// Cerca per nom
static Future<List<Person>?> searchActors(String query) async { ... }

// Filmografia (crèdits de films d'un actor)
static Future<List<Movie>?> getActorMovies(int personId) async { ... }
```

### 3.4 `PersonController` — `controllers/nuevo/person_controller.dart`

Equivalent al `MoviesController` original però per a actors:

| `MoviesController` (original) | `PersonController` (nou) |
|---|---|
| `mainTopRatedMovies` | `popularActors` |
| `watchListMovies` | `favoriteActors` |
| `addToWatchList(movie)` | `addToFavorites(actor)` |
| `isInWatchList(movie)` | `isInFavorites(actor)` |
| Carrega en `onInit()` | Carrega en `onInit()` |

### 3.5 Pantalla principal — `screens/nuevo/home_screen_actors.dart`

Estructura visual equivalent a l'original `home_screen.dart`:

| `home_screen.dart` (original) | `home_screen_actors.dart` (nou) |
|---|---|
| Carrusel horitzontal de films | Carrusel horitzontal d'actors |
| TabBar: Now Playing / Upcoming / Top Rated / Popular | TabBar: All / Acting / Directing / Production |
| `TopRatedItem` widget | `ActorTopItem` widget |
| `TabBuilder` widget | `ActorTabBuilder` widget |
| `MoviesController` | `PersonController` |

El filtre per departament al `ActorTabBuilder`:
```dart
// Filtra actors pel seu camp knownForDepartment
final items = source
    .where((p) => p.knownForDepartment.toLowerCase() == departmentFilter!.toLowerCase())
    .take(6)
    .toList();
```

### 3.6 Pantalla de detall — `screens/nuevo/person_detail_screen.dart`

Equivalent a `details_screen.dart` però per a actors. Conté:

1. **Capçalera**: foto de portada + nom + popularitat (badge)
2. **Metadades**: aniversari i lloc de naixement
3. **Pestanya "About Actor"**: biografia completa (carregada via `getActorDetails()`)
4. **Pestanya "Movies"**: filmografia amb poster — en tocar navega a `DetailsScreen` (original)

```dart
// FutureBuilder per carregar detalls complets
FutureBuilder<Person?>(
  future: personController.getActorDetails(person.id),
  builder: (context, snapshot) {
    final personDetails = snapshot.data ?? person;  // usa dades bàsiques mentre espera
    ...
  },
)
```

### 3.7 Cerca — `screens/nuevo/actor_search_screen.dart`

- Usa `ActorSearchController` (nou) en lloc de `SearchController1` (original)
- Crida `ApiService.searchActors(query)` → endpoint `/search/person`
- Mostra resultats amb foto + `ActorInfos` widget
- En tocar → navega a `PersonDetailScreen`

### 3.8 Favorits — `screens/nuevo/favorite_actors_screen.dart`

- Llegeix `PersonController.favoriteActors` (llista observable)
- El botó ♡ a `PersonDetailScreen` crida `personController.addToFavorites(actor)`
- Estat buit amb missatge explicatiu

### 3.9 Navegació — canvis a arxius existents

**`bottom_navigator_controller.dart`** — substitueix les 3 pantalles originals:
```dart
// ABANS (películes):              DESPRÉS (actors):
HomeScreen()          →            HomeScreenActors()
SearchScreen()        →            ActorSearchScreen()
WatchList()           →            FavoriteActorsScreen()
// + HomeScreenActors() (4a)       (eliminada, ja és la 1a)
```

**`screens/main.dart`** — actualitza icones i etiquetes:
```
Pestanya 0: 🏠 Actors    (era "Home")
Pestanya 1: 🔍 Search    (era "Search" per films)
Pestanya 2: ♡  Favorites (era "Watch list")
```

**`api_end_points.dart`** — afegit:
```dart
static const popularActors = "person/popular";
```

**`android/AndroidManifest.xml`** i **`ios/Runner/Info.plist`** — nom de l'app: `Actors`

---

## 4. Bug fix: `Movie.fromMap()` i null-safety

El endpoint `/person/{id}/movie_credits` pot retornar entrades sense `genre_ids`.
El codi original fallava aquí:

```dart
// ORIGINAL (codi que petava):
genreIds: List<int>.from(map['genre_ids']),   // crash si genre_ids és null

// CORREGIT:
genreIds: List<int>.from(map['genre_ids'] ?? []),  // llista buida si és null
```

Això feia que tota la crida `getActorMovies()` retornés `null` (el `try/catch` capturava
l'excepció) i la pestanya "Movies" del detall no mostrava cap resultat.

---

## 5. Flux complet de l'app

```
Inici (main.dart)
  └── MyApp (GetMaterialApp)
        └── Main (screens/main.dart)
              └── BottomNavigationBar (3 pestanyes)
                    ├── [0] HomeScreenActors
                    │       ├── PersonController.onInit() → getPopularActors()
                    │       ├── Carrusel → ActorTopItem → [tap] PersonDetailScreen
                    │       └── TabBar (All/Acting/Directing/Production)
                    │               └── ActorTabBuilder → [tap] PersonDetailScreen
                    │
                    ├── [1] ActorSearchScreen
                    │       ├── TextField + ActorSearchController
                    │       ├── searchActors(query) → TMDB /search/person
                    │       └── Resultats → [tap] PersonDetailScreen
                    │
                    └── [2] FavoriteActorsScreen
                            └── PersonController.favoriteActors (observable)

PersonDetailScreen
  ├── Header: foto, nom, popularitat
  ├── Metadades: aniversari, lloc de naixement
  ├── FutureBuilder → getActorDetails(id) → /person/{id}
  ├── Pestanya "About Actor" → biography
  └── Pestanya "Movies" → getActorMovies(id) → /person/{id}/movie_credits
                              └── [tap] DetailsScreen (pantalla original de films)
```

---

## 6. Dependències del projecte (`pubspec.yaml`)

| Paquet | Versió | Ús |
|---|---|---|
| `get` | ^4.6.5 | Gestió d'estat, navegació, snackbars |
| `http` | ^1.2.2 | Peticions REST a TMDB |
| `flutter_svg` | ^2.0.15 | Icones SVG (Home, Search, Star, etc.) |
| `fade_shimmer` | ^2.0.1 | Efecte de càrrega en imatges |

---

## 7. Conceptes clau de Dart/Flutter usats

### `async` / `await`
```dart
// Les crides a TMDB són asíncrones: la UI no es bloqueja mentre espera
static Future<List<Person>?> getPopularActors() async {
  final response = await http.get(url);   // espera la resposta
  ...
}
```

### `GetX` — `.obs` i `Obx`
```dart
var popularActors = <Person>[].obs;  // llista reactiva

// Al widget:
Obx(() => controller.isLoading.value
    ? CircularProgressIndicator()
    : ListView(...))
// Obx es reconstrueix automàticament quan canvia isLoading o popularActors
```

### `FutureBuilder`
```dart
FutureBuilder<List<Movie>?>(
  future: ApiService.getActorMovies(person.id),
  builder: (context, snapshot) {
    if (!snapshot.hasData) return CircularProgressIndicator();
    return ListView(...);
  },
)
```
Diferència amb `Obx`: `FutureBuilder` és per a futures únics (es llança una sola vegada);
`Obx` és per a valors observables que poden canviar múltiples cops.

### `factory` constructors
```dart
factory Person.fromMap(Map<String, dynamic> map) { ... }
factory Person.fromDetailsMap(Map<String, dynamic> map) { ... }
```
Dos constructors factory per al mateix model perquè TMDB retorna estructures
lleugerament diferents segons l'endpoint (la llista no inclou `biography`).

### `IndexedStack` vs `Navigator`
```dart
// La navegació principal usa IndexedStack: totes les pantalles estan en memòria
// i mantenen el seu estat en canviar de pestanya
IndexedStack(
  index: controller.index.value,
  children: controller.screens,
)
```

---

## 8. Checklist del lliurament

- [ ] Codi pujat a GitHub
- [ ] Comentaris en tot el codi nou (`nuevo/`)
- [ ] Vídeo demostratiu que mostri:
  - Pantalla principal amb carrusel d'actors
  - Filtres per departament (All / Acting / Directing / Production)
  - Tap sobre un actor → pantalla de detall
  - Pestanya "About Actor" (biografia)
  - Pestanya "Movies" (filmografia, tap navega al detall de la pel·lícula)
  - Cerca d'actors per nom
  - Afegir/treure actors de Favorits
  - Pantalla de Favorits
- [ ] Documentació funcional (aquest arxiu o similar)
- [ ] Enlace al GitHub al README
