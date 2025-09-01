import 'package:flutter/material.dart';


// Provider class for managing home screen state
class HomeProvider extends ChangeNotifier {
  int _currentIndex = 0;
  int _nextIndex = 0;
  bool _isTransitioning = false;

  // Getters
  int get currentIndex => _currentIndex;
  int get nextIndex => _nextIndex;
  bool get isTransitioning => _isTransitioning;

  // Character data
  final List<Map<String, dynamic>> char = [
    {
      'title': 'Street',
      'subtitle': "underhood",
      'imagepath': "assets/3.png",
      'name': "Bruno",
    },
    {
      'title': 'Tech',
      'subtitle': "musicdown",
      'imagepath': "assets/5.png",
      "name": "Oscar",
    },
    {
      'title': 'Fight',
      'subtitle': "street warrior",
      'imagepath': "assets/6.png",
      "name": "Stiven",
    },
    {
      'title': 'Candy',
      'subtitle': "sweet team",
      'imagepath': "assets/1.png",
      "name": "Lilith",
    },
    {
      'title': 'Funk',
      'subtitle': "funny style",
      'imagepath': "assets/4.png",
      "name": "Jeremy",
    },
    {
      'title': 'Just',
      'subtitle': "dance crew",
      'imagepath': "assets/2.png",
      "name": "Hanna",
    },
  ];

  final List<List<Color>> gradients = [
    [Color(0xffB61011), Color(0xffD51713)],
    [Color(0xffF57C00), Color.fromARGB(255, 236, 167, 5)],
    [Color.fromARGB(255, 50, 209, 36), Color.fromARGB(255, 47, 175, 54)],
    [Color.fromARGB(255, 56, 142, 182), Color.fromARGB(255, 75, 198, 235)],
    [Color.fromARGB(255, 4, 38, 192), Color.fromARGB(255, 5, 50, 250)],
    [Color(0xff4A148C), Color(0xff7B1FA2)],
  ];

  final List<Color> imgclr = [
    Color(0xffB61011),
    Color(0xffF57C00),
    Color.fromARGB(255, 50, 209, 36),
    Color.fromARGB(255, 57, 148, 190),
    Color.fromARGB(255, 30, 68, 236),
    Color.fromARGB(255, 96, 21, 128),
  ];

  // Methods to update state
  void startTransition(int direction) {
    _isTransitioning = true;
    _nextIndex = (_currentIndex + direction) % char.length;
    if (_nextIndex < 0) _nextIndex = char.length - 1;
    notifyListeners();
  }

  void completeTransition() {
    _currentIndex = _nextIndex;
    _isTransitioning = false;
    notifyListeners();
  }
}