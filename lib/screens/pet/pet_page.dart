import 'dart:math';
import 'package:flutter/material.dart';

class PetCompanionPage extends StatefulWidget {
  const PetCompanionPage({super.key});

  @override
  State<PetCompanionPage> createState() => _PetCompanionPageState();
}

class _PetCompanionPageState extends State<PetCompanionPage> {
  int _catFeed = 0;
  int _dogFeed = 0;

  bool _catGrown = false;
  bool _dogGrown = false;

  double _catX = 0;
  double _dogX = 0;

  void feedCat() {
    setState(() {
      _catFeed++;
      if (_catFeed >= 3) _catGrown = true;
      _catX = Random().nextDouble() * 200;
    });
  }

  void feedDog() {
    setState(() {
      _dogFeed++;
      if (_dogFeed >= 3) _dogGrown = true;
      _dogX = Random().nextDouble() * 200;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Pet Companion")),
      body: Stack(
        children: [
          // Background
          Container(
            color: Colors.blue[50],
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                const SizedBox(height: 10),
                const Text("Feed your pets 3 times to help them grow!",
                    style: TextStyle(fontSize: 16)),
                const SizedBox(height: 20),

                // Cat
                Expanded(
                  child: Stack(
                    children: [
                      AnimatedPositioned(
                        duration: const Duration(milliseconds: 500),
                        left: _catX,
                        bottom: 0,
                        child: Text(
                          "🐱",
                          style: TextStyle(fontSize: _catGrown ? 72 : 48),
                        ),
                      ),
                    ],
                  ),
                ),

                // Cat feed button
                ElevatedButton(
                  onPressed: _catFeed < 3 ? feedCat : null,
                  child: Text("Feed Kitty (${_catFeed}/3)"),
                ),

                const SizedBox(height: 20),

                // Dog
                Expanded(
                  child: Stack(
                    children: [
                      AnimatedPositioned(
                        duration: const Duration(milliseconds: 500),
                        left: _dogX,
                        bottom: 0,
                        child: Text(
                          "🐶",
                          style: TextStyle(fontSize: _dogGrown ? 72 : 48),
                        ),
                      ),
                    ],
                  ),
                ),

                // Dog feed button
                ElevatedButton(
                  onPressed: _dogFeed < 3 ? feedDog : null,
                  child: Text("Feed Puppy (${_dogFeed}/3)"),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
