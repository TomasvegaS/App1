import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/pokemon.dart';

class PokeService {
  static const String _baseUrl = 'https://pokeapi.co/api/v2';

  Future<Pokemon> obtenerPokemon(String idONombre) async {
    final url = Uri.parse('$_baseUrl/pokemon/$idONombre');
    final response = await http.get(url);

    if (response.statusCode == 200) {
      return Pokemon.fromJson(
        jsonDecode(response.body) as Map<String, dynamic>,
      );
    }
    if (response.statusCode == 404) {
      throw Exception('Pokémon "$idONombre" no encontrado');
    }
    throw Exception('Error del servidor: ${response.statusCode}');
  }
}
