import 'dart:convert';
import 'package:movies/api/api.dart';
import 'package:movies/api/api_end_points.dart';
import 'package:movies/models/movie.dart';
import 'package:http/http.dart' as http;
import 'package:movies/models/review.dart';
import 'package:movies/models/nuevo/person.dart';

class ApiService {
  static Future<List<Movie>?> getTopRatedMovies() async {
    List<Movie> movies = [];
    try {
      http.Response response = await http.get(Uri.parse(
          '${Api.baseUrl}movie/top_rated?api_key=${Api.apiKey}&language=en-US&page=1'));
      var res = jsonDecode(response.body);
      res['results'].skip(6).take(5).forEach(
            (m) => movies.add(
              Movie.fromMap(m),
            ),
          );
      return movies;
    } catch (e) {
      return null;
    }
  }

  static Future<List<Movie>?> getCustomMovies(String url) async {
    List<Movie> movies = [];
    try {
      http.Response response =
          await http.get(Uri.parse('${Api.baseUrl}movie/$url'));
      var res = jsonDecode(response.body);
      res['results'].take(6).forEach(
            (m) => movies.add(
              Movie.fromMap(m),
            ),
          );
      return movies;
    } catch (e) {
      return null;
    }
  }

  static Future<List<Movie>?> getSearchedMovies(String query) async {
    List<Movie> movies = [];
    try {
      http.Response response = await http.get(Uri.parse(
          'https://api.themoviedb.org/3/search/movie?api_key=YourApiKey&language=en-US&query=$query&page=1&include_adult=false'));
      var res = jsonDecode(response.body);
      res['results'].forEach(
        (m) => movies.add(
          Movie.fromMap(m),
        ),
      );
      return movies;
    } catch (e) {
      return null;
    }
  }

  static Future<List<Review>?> getMovieReviews(int movieId) async {
    List<Review> reviews = [];
    try {
      http.Response response = await http.get(Uri.parse(
          'https://api.themoviedb.org/3/movie/$movieId/reviews?api_key=${Api.apiKey}&language=en-US&page=1'));
      var res = jsonDecode(response.body);
      res['results'].forEach(
        (r) {
          reviews.add(
            Review(
                author: r['author'],
                comment: r['content'],
                rating: r['author_details']['rating']),
          );
        },
      );
      return reviews;
    } catch (e) {
      return null;
    }
  }

  // ── Nuevos métodos para actores (añadidos sin modificar los métodos originales) ──

  /// Obtiene la lista de personas/actores populares desde TMDB (/person/popular)
  static Future<List<Person>?> getPopularActors() async {
    List<Person> actors = [];
    try {
      http.Response response = await http.get(Uri.parse(
          '${Api.baseUrl}${ApiEndPoints.popularActors}?api_key=${Api.apiKey}&language=en-US&page=1'));
      var res = jsonDecode(response.body);
      res['results'].take(20).forEach(
        (a) => actors.add(Person.fromMap(a)),
      );
      // Ordena por popularidad descendente
      actors.sort((a, b) => b.popularity.compareTo(a.popularity));
      return actors;
    } catch (e) {
      return null;
    }
  }

  /// Obtiene el detalle completo de un actor por su ID (/person/{id})
  static Future<Person?> getActorDetails(int personId) async {
    try {
      http.Response response = await http.get(Uri.parse(
          '${Api.baseUrl}person/$personId?api_key=${Api.apiKey}&language=en-US'));
      var res = jsonDecode(response.body);
      return Person.fromDetailsMap(res);
    } catch (e) {
      return null;
    }
  }

  /// Busca actores/personas por nombre (/search/person)
  static Future<List<Person>?> searchActors(String query) async {
    if (query.trim().isEmpty) return [];
    List<Person> actors = [];
    try {
      http.Response response = await http.get(Uri.parse(
          '${Api.baseUrl}search/person?api_key=${Api.apiKey}&language=en-US&query=$query&page=1&include_adult=false'));
      var res = jsonDecode(response.body);
      res['results'].forEach((a) => actors.add(Person.fromMap(a)));
      actors.sort((a, b) => b.popularity.compareTo(a.popularity));
      return actors;
    } catch (e) {
      return null;
    }
  }

  /// Obtiene las películas en las que ha participado un actor (/person/{id}/movie_credits)
  static Future<List<Movie>?> getActorMovies(int personId) async {
    List<Movie> movies = [];
    try {
      http.Response response = await http.get(Uri.parse(
          '${Api.baseUrl}person/$personId/movie_credits?api_key=${Api.apiKey}&language=en-US'));
      var res = jsonDecode(response.body);
      res['cast'].forEach((m) => movies.add(Movie.fromMap(m)));
      return movies;
    } catch (e) {
      return null;
    }
  }

}
