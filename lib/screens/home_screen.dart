import 'package:fighter_animation/providers/home_provider.dart';
import 'package:flutter/material.dart';
import 'dart:math' as math;

import 'package:provider/provider.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  late PageController _pageController;
  late AnimationController _transitionController;
  late Animation<double> _revealAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    _transitionController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    _revealAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _transitionController, curve: Curves.easeInOut),
    );

    // Initialize with default forward animation
    _slideAnimation = Tween<Offset>(
      begin: const Offset(1.0, 0.0),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _transitionController,
        curve: Curves.easeOutCubic,
      ),
    );
  }

  @override
  void dispose() {
    _pageController.dispose();
    _transitionController.dispose();
    super.dispose();
  }

  void _handlePageChange(int direction) {
    final provider = Provider.of<HomeProvider>(context, listen: false);
    
    if (provider.isTransitioning) return;

    provider.startTransition(direction);

    // Set up slide animation based on direction
    if (direction > 0) {
      // Forward: slide from right to center
      _slideAnimation = Tween<Offset>(
        begin: const Offset(1.0, 0.0),
        end: Offset.zero,
      ).animate(
        CurvedAnimation(
          parent: _transitionController,
          curve: Curves.easeOutCubic,
        ),
      );
    } else {
      // Reverse: slide from left to center
      _slideAnimation = Tween<Offset>(
        begin: const Offset(-1.0, 0.0),
        end: Offset.zero,
      ).animate(
        CurvedAnimation(
          parent: _transitionController,
          curve: Curves.easeOutCubic,
        ),
      );
    }

    _transitionController.forward().then((_) {
      provider.completeTransition();
      _transitionController.reset();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: GestureDetector(
        onPanUpdate: (details) {
          // Handle horizontal swipes
          if (details.delta.dx > 5) {
            _handlePageChange(-1); // Swipe right (previous page)
          } else if (details.delta.dx < -5) {
            _handlePageChange(1); // Swipe left (next page)
          }
        },
        child: Stack(
          children: [
            // Current page (background and animating content)
            Consumer<HomeProvider>(
              builder: (context, provider, child) {
                return _buildPage(provider.currentIndex, provider);
              },
            ),

            // Transition animations
            Consumer<HomeProvider>(
              builder: (context, provider, child) {
                if (!provider.isTransitioning) return SizedBox.shrink();
                
                return AnimatedBuilder(
                  animation: _transitionController,
                  builder: (context, child) {
                    return Stack(
                      children: [
                        // Background with circular reveal
                        ClipPath(
                          clipper: CircularRevealClipper(
                            fraction: _revealAnimation.value,
                            centerX: MediaQuery.of(context).size.width / 2,
                            centerY: MediaQuery.of(context).size.height / 2,
                          ),
                          child: _buildBackground(provider.nextIndex, provider),
                        ),
                        // Content with slide animation
                        SlideTransition(
                          position: _slideAnimation,
                          child: _buildAnimatingContent(provider.nextIndex, provider),
                        ),
                      ],
                    );
                  },
                );
              },
            ),

            // Fixed elements (always on top, never animate)
            _buildFixedElements(),
          ],
        ),
      ),
    );
  }

  Widget _buildBackground(int index, HomeProvider provider) {
    return Stack(
      children: [
        // Background Gradient
        Container(
          height: MediaQuery.sizeOf(context).height,
          width: double.infinity,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.bottomCenter,
              end: Alignment.topCenter,
              colors: provider.gradients[index],
            ),
          ),
        ),
        // Overlay Image with color
        Image.asset("assets/7.png", color: provider.imgclr[index]),
      ],
    );
  }

  // Only the animating content (title, subtitle, image, name)
  Widget _buildAnimatingContent(int index, HomeProvider provider) {
    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Center(
            child: Text(
              provider.char[index]['title'].toString().toUpperCase(),
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 70,
                color: Colors.white,
                fontFamily: 'Roboto',
                letterSpacing: 2.0,
                height: 1.0,
              ),
            ),
          ),
          Center(
            child: Text(
              provider.char[index]['subtitle'].toString().toLowerCase(),
              style: const TextStyle(
                fontWeight: FontWeight.w500,
                fontSize: 20,
                color: Colors.white,
                fontFamily: 'Roboto',
                letterSpacing: 2.0,
                height: 1.0,
              ),
            ),
          ),
          SizedBox(height: 2),
          Image.asset(provider.char[index]['imagepath']),
          Center(
            child: Text(
              provider.char[index]['name'].toString(),
              style: const TextStyle(
                fontWeight: FontWeight.w500,
                fontSize: 20,
                color: Colors.white,
                fontFamily: 'Roboto',
                letterSpacing: 2.0,
                height: 1.0,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Fixed elements that don't animate (white button and bottom navbar)
  Widget _buildFixedElements() {
    return Stack(
      children: [
        // White button positioned above the bottom navbar
        Positioned(
          bottom: 100,
          left: 0,
          right: 0,
          child: Center(
            child: GestureDetector(
              onTap: () => _handlePageChange(1),
              child: Container(
                height: 80,
                width: 80,
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                ),
                child: Center(child: Icon(Icons.add)),
              ),
            ),
          ),
        ),
        // Bottom Navigation with U-shape
        Positioned(
          bottom: 0,
          left: 0,
          right: 0,
          child: ClipPath(
            clipper: UShapeClipper(),
            child: ClipRRect(
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(500),
                topRight: Radius.circular(500),
              ),
              child: Container(
                height: 80,
                decoration: BoxDecoration(color: Colors.black),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPage(int index, HomeProvider provider) {
    return Stack(
      children: [
        _buildBackground(index, provider),
        _buildAnimatingContent(index, provider)
      ],
    );
  }
}

// Custom Clipper for Circular Reveal Effect
class CircularRevealClipper extends CustomClipper<Path> {
  final double fraction;
  final double centerX;
  final double centerY;

  CircularRevealClipper({
    required this.fraction,
    required this.centerX,
    required this.centerY,
  });

  @override
  Path getClip(Size size) {
    // Calculate the maximum radius needed to cover the entire screen
    double maxRadius = math.sqrt(
      math.pow(math.max(centerX, size.width - centerX), 2) +
          math.pow(math.max(centerY, size.height - centerY), 2),
    );

    // Current radius based on animation fraction
    double currentRadius = maxRadius * fraction;

    Path path = Path();
    path.addOval(
      Rect.fromCircle(center: Offset(centerX, centerY), radius: currentRadius),
    );

    return path;
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) {
    return oldClipper != this;
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is CircularRevealClipper &&
            runtimeType == other.runtimeType &&
            fraction == other.fraction &&
            centerX == other.centerX &&
            centerY == other.centerY;
  }

  @override
  int get hashCode => fraction.hashCode ^ centerX.hashCode ^ centerY.hashCode;
}

// Keep the original UShapeClipper if needed elsewhere
class UShapeClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    double centerX = size.width / 2;
    double radius = 40;

    Path path = Path();
    path.lineTo(0, 0);
    path.lineTo(centerX - radius * 2, 0);
    path.quadraticBezierTo(centerX, radius * 2, centerX + radius * 2, 0);
    path.lineTo(size.width, 0);
    path.lineTo(size.width, size.height);
    path.lineTo(0, size.height);
    path.close();

    return path;
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}

// Wrapper widget to provide the HomeScreenProvider
class HomeScreenWrapper extends StatelessWidget {
  const HomeScreenWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => HomeProvider(),
      child: const HomeScreen(),
    );
  }
}