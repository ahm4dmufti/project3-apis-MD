// =====================================================
// 1. IMPORTS
// =====================================================
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

// =====================================================
// 2. COLOURS (the same colours as the Gust logo)
// =====================================================
const ember = Color(0xFFE46F4C); // orange (the play button)
const emberLight = Color(0xFFF08A62); // brighter orange for dark mode
const deepSea = Color(0xFF23465A); // dark blue (the wind)
const mist = Color(0xFFE7F2F6); // very light blue
const night = Color(0xFF16303D); // very dark blue

// =====================================================
// 3. THE MODEL: one film
// =====================================================
class Film {
  final String title;
  final String director;
  final String image;

  Film({required this.title, required this.director, required this.image});

  // Translate JSON text into a real Dart object
  factory Film.fromJson(Map<String, dynamic> json) {
    return Film(
      title: json['title'],
      director: json['director'],
      image: json['image'],
    );
  }
}

// =====================================================
// 4. THE REQUEST: download the films
// =====================================================
Future<List<Film>> fetchFilms() async {
  final url = Uri.parse('https://ghibliapi.vercel.app/films');

  // Send the request and wait for the answer
  final response = await http.get(url);

  // Turn the JSON text into a Dart List (it starts with [ )
  final List filmsList = jsonDecode(response.body);

  // Build a Film for each item, then return the list
  return filmsList.map((item) => Film.fromJson(item)).toList();
}

// =====================================================
// 5. START THE APP
// =====================================================
void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: FilmsPage(),
    );
  }
}

// =====================================================
// 6. THE PAGE: list, search, dark mode, setState
// =====================================================
class FilmsPage extends StatefulWidget {
  const FilmsPage({super.key});

  @override
  State<FilmsPage> createState() => _FilmsPageState();
}

class _FilmsPageState extends State<FilmsPage> {
  List<Film> films = []; // empty at the start
  bool isSearching = false; // is the search box open?
  String searchText = ''; // what the user typed
  bool isDark = false; // false = light mode, true = dark mode

  @override
  void initState() {
    super.initState();
    getFilms(); // start downloading when the page opens
  }

  Future<void> getFilms() async {
    final result = await fetchFilms();
    setState(() {
      films = result; // the list is full: draw the screen again
    });
  }

  @override
  Widget build(BuildContext context) {
    // Only the films whose title has the search text
    final shownFilms = films
        .where((film) =>
            film.title.toLowerCase().contains(searchText.toLowerCase()))
        .toList();

    // Pick the colours and the logo for light or dark mode
    final pageColor = isDark ? night : mist;
    final barColor = isDark ? deepSea : Colors.white;
    final textColor = isDark ? mist : deepSea;
    final logo = isDark ? 'assets/logo_dark.png' : 'assets/logo_light.png';

    return Scaffold(
      backgroundColor: pageColor,
      appBar: AppBar(
        backgroundColor: barColor,
        foregroundColor: textColor,
        centerTitle: true,
        // Hide the title while the search box is open
        title: isSearching
            ? null
            : Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Image.asset(logo, height: 32),
                  const SizedBox(width: 10),
                  const Text(
                    'Ghibli Films',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      letterSpacing: 2,
                    ),
                  ),
                ],
              ),
        actions: [
          // The search box: its width grows from 0 to 200
          AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            width: isSearching ? 200 : 0,
            decoration: BoxDecoration(
              color: pageColor,
              borderRadius: BorderRadius.circular(20),
            ),
            child: isSearching
                ? TextField(
                    autofocus: true,
                    cursorColor: ember,
                    style: TextStyle(color: textColor),
                    decoration: const InputDecoration(
                      hintText: 'Search films...',
                      hintStyle: TextStyle(color: Colors.grey),
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.symmetric(horizontal: 16),
                    ),
                    onChanged: (value) {
                      setState(() {
                        searchText = value;
                      });
                    },
                  )
                : null,
          ),
          // The search button: search icon opens, close icon closes
          IconButton(
            icon: Icon(isSearching ? Icons.close : Icons.search),
            onPressed: () {
              setState(() {
                isSearching = !isSearching;
                searchText = ''; // clear the search
              });
            },
          ),
          // The dark mode button: moon = go dark, sun = go light
          IconButton(
            icon: Icon(isDark ? Icons.light_mode : Icons.dark_mode),
            onPressed: () {
              setState(() {
                isDark = !isDark;
              });
            },
          ),
        ],
      ),
      body: films.isEmpty
          ? LoadingView(isDark: isDark)
          : shownFilms.isEmpty
              ? Center(
                  child: Text(
                    'No films found',
                    style: TextStyle(color: textColor),
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(8),
                  itemCount: shownFilms.length,
                  itemBuilder: (context, index) {
                    return FilmCard(film: shownFilms[index], isDark: isDark);
                  },
                ),
    );
  }
}

// =====================================================
// 7. THE LOADING SCREEN (while the list is empty)
// =====================================================
class LoadingView extends StatelessWidget {
  final bool isDark;

  const LoadingView({super.key, required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Image.asset(
            isDark ? 'assets/logo_dark.png' : 'assets/logo_light.png',
            width: 140,
          ),
          const SizedBox(height: 20),
          Text(
            'Ghibli Films',
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: isDark ? mist : deepSea,
              letterSpacing: 2,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Loading the films...',
            style: TextStyle(fontSize: 16, color: isDark ? emberLight : ember),
          ),
          const SizedBox(height: 30),
          CircularProgressIndicator(color: isDark ? emberLight : ember),
        ],
      ),
    );
  }
}

// =====================================================
// 8. ONE FILM CARD (one row of the list)
// =====================================================
class FilmCard extends StatelessWidget {
  final Film film;
  final bool isDark;

  const FilmCard({super.key, required this.film, required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Card(
      color: isDark ? deepSea : Colors.white,
      elevation: 4,
      margin: const EdgeInsets.all(8),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      clipBehavior: Clip.antiAlias, // round the picture corners
      child: Row(
        children: [
          Image.network(
            film.image,
            width: 100,
            height: 150,
            fit: BoxFit.cover,
            // If the picture can't load, show a movie icon instead
            errorBuilder: (context, error, stackTrace) {
              return Container(
                width: 100,
                height: 150,
                color: isDark ? night : mist,
                child: const Icon(Icons.movie, color: ember, size: 40),
              );
            },
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  film.title,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: isDark ? mist : deepSea,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Directed by ${film.director}',
                  style: TextStyle(color: isDark ? emberLight : ember),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
