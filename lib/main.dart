import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

void main() {
  runApp(const PokemonApp());
}

class PokemonApp extends StatelessWidget {
  const PokemonApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Pokémon API',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: Colors.red,
        useMaterial3: true,
      ),
      home: const PokemonPage(),
    );
  }
}

class PokemonPage extends StatefulWidget {
  const PokemonPage({super.key});

  @override
  State<PokemonPage> createState() => _PokemonPageState();
}

class _PokemonPageState extends State<PokemonPage> {
  List<Map<String, dynamic>> pokemons = [];

  int offset = 0;
  bool isLoading = false;

  final ScrollController _scrollController =
      ScrollController();

  Future<void> fetchPokemons() async {
    if (isLoading) return;

    setState(() {
      isLoading = true;
    });

    final response = await http.get(
      Uri.parse(
        'https://pokeapi.co/api/v2/pokemon?limit=5&offset=$offset',
      ),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);

      List results = data['results'];

      for (var pokemon in results) {
        final detailResponse =
            await http.get(Uri.parse(pokemon['url']));

        if (detailResponse.statusCode == 200) {
          pokemons.add(
            jsonDecode(detailResponse.body),
          );
        }
      }

      setState(() {
        offset += 5; // Incrementamos el offset para la próxima carga
        isLoading = false;
      });
    }
  }

  @override
  void initState() {
    super.initState();

    fetchPokemons();

    _scrollController.addListener(() {
      if (_scrollController.position.pixels >=
          _scrollController.position.maxScrollExtent - 100) {
        fetchPokemons();
      }
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pokémon API Flutter'),
        centerTitle: true,
      ),
      body: GridView.builder(
  controller: _scrollController,

  gridDelegate:
      const SliverGridDelegateWithFixedCrossAxisCount(
    crossAxisCount: 2, // 4 tarjetas por fila
    crossAxisSpacing: 10,
    mainAxisSpacing: 10,
    childAspectRatio: 0.35,
  ),

  itemCount:
      pokemons.length + (isLoading ? 1 : 0),

  itemBuilder: (context, index) {

          final pokemon = pokemons[index];

          final name = pokemon['name'];
          final image =
              pokemon['sprites']['front_default'];

          final abilities =
              pokemon['abilities'] as List;

          final types =
              pokemon['types'] as List;

          final stats =
              pokemon['stats'] as List;

          return Card(
            elevation: 4,
            margin: const EdgeInsets.all(12),

            child: Padding(
              padding: const EdgeInsets.all(20),

              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Image.network(
                    image,
                    height: 120, // Esto es la altura de la imagen
                    errorBuilder:
                        (context, error, stackTrace) {
                      return const Icon(
                        Icons.image_not_supported,
                      );
                    },
                  ),

                  Text(
                  name.toString().toUpperCase(),
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                  const SizedBox(height: 12), // Espacio entre la imagen y los datos

                  // MÁS DE 10 DATOS

                  Text('ID: ${pokemon['id']}'),

                  Text(
                    'Altura: ${pokemon['height']}',
                  ),

                  Text(
                    'Peso: ${pokemon['weight']}',
                  ),

                  Text(
                    'Experiencia Base: ${pokemon['base_experience']}',
                  ),

                  Text(
                    'Orden: ${pokemon['order']}',
                  ),

                  Text(
                    'Especie: ${pokemon['species']['name']}',
                  ),

                  Text(
                    'Tipos: ${types.map((t) => t['type']['name']).join(", ")}',
                  ),

                  Text(
                    'Habilidades: ${abilities.map((a) => a['ability']['name']).join(", ")}',
                  ),

                  Text(
                    'HP: ${stats[0]['base_stat']}',
                  ),

                  Text(
                    'Ataque: ${stats[1]['base_stat']}',
                  ),

                  Text(
                    'Defensa: ${stats[2]['base_stat']}',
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