import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../widgets/gradient_button.dart';

class OnboardingScreen extends StatefulWidget {
  final VoidCallback onComplete;

  const OnboardingScreen({
    super.key,
    required this.onComplete,
  });

  @override
  _OnboardingScreenState createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  final List<Map<String, dynamic>> _onboardingData = [
    {
      'title': 'Welcome to Bulk in a Bowl',
      'subtitle': 'Your personal muscle meal rotation planner',
      'description': 'Plan your meals, track your progress, and achieve your fitness goals with ease.',
      'icon': '🍽️',
      'color': Color(0xFF3B82F6),
      'gradient': [Color(0xFF3B82F6), Color(0xFF8B5CF6)],
    },
    {
      'title': 'Meal Planning Made Simple',
      'subtitle': 'Create and organize your meal bank',
      'description': 'Add your favorite meals with nutritional info, prep time, and ingredients. Plan your weekly meals with just a few taps.',
      'icon': '📋',
      'color': Color(0xFF10B981),
      'gradient': [Color(0xFF10B981), Color(0xFF14B8A6)],
    },
    {
      'title': 'Smart Shopping Lists',
      'subtitle': 'Never forget ingredients again',
      'description': 'Automatically generate shopping lists from your meal plans. Organize by category and track your shopping progress.',
      'icon': '🛒',
      'color': Color(0xFF8B5CF6),
      'gradient': [Color(0xFF8B5CF6), Color(0xFFEC4899)],
    },
    {
      'title': 'Track Your Progress',
      'subtitle': 'Monitor your fitness journey',
      'description': 'Log your daily nutrition intake, track weight progress, and visualize your journey towards your goals.',
      'icon': '📊',
      'color': Color(0xFFF97316),
      'gradient': [Color(0xFFF97316), Color(0xFFEC4899)],
    },
    {
      'title': "You're All Set!",
      'subtitle': 'Ready to start your fitness journey',
      'description': 'Set up your profile, add your first meals, and start planning your way to a healthier, stronger you.',
      'icon': '🚀',
      'color': Color(0xFFEC4899),
      'gradient': [Color(0xFFEC4899), Color(0xFF8B5CF6)],
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // Skip button
            Align(
              alignment: Alignment.topRight,
              child: Padding(
                padding: EdgeInsets.all(16),
                child: TextButton(
                  onPressed: widget.onComplete,
                  child: Text(
                    'Skip',
                    style: TextStyle(
                      color: Colors.grey[600],
                      fontSize: 16,
                    ),
                  ),
                ),
              ),
            ),
            
            // Page content
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                onPageChanged: (index) {
                  setState(() {
                    _currentPage = index;
                  });
                },
                itemCount: _onboardingData.length,
                itemBuilder: (context, index) {
                  final data = _onboardingData[index];
                  return _buildOnboardingPage(data);
                },
              ),
            ),
            
            // Bottom section with indicators and buttons
            Container(
              padding: EdgeInsets.all(24),
              child: Column(
                children: [
                  // Page indicators
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(
                      _onboardingData.length,
                      (index) => Container(
                        margin: EdgeInsets.symmetric(horizontal: 4),
                        width: _currentPage == index ? 24 : 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: _currentPage == index 
                              ? _onboardingData[index]['color']
                              : Colors.grey[300],
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: 32),
                  
                  // Navigation buttons
                  Row(
                    children: [
                      // Back button (hidden on first page)
                      if (_currentPage > 0)
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () {
                              _pageController.previousPage(
                                duration: Duration(milliseconds: 300),
                                curve: Curves.easeInOut,
                              );
                            },
                            style: OutlinedButton.styleFrom(
                              padding: EdgeInsets.symmetric(vertical: 16),
                              side: BorderSide(color: Colors.grey[400]!),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: Text(
                              'Back',
                              style: TextStyle(
                                color: Colors.grey[700],
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      
                      if (_currentPage > 0) SizedBox(width: 16),
                      
                      // Next/Get Started button
                      Expanded(
                        child: GradientButton(
                          text: _currentPage == _onboardingData.length - 1 
                              ? 'Get Started' 
                              : 'Next',
                          onPressed: () {
                            if (_currentPage == _onboardingData.length - 1) {
                              widget.onComplete();
                            } else {
                              _pageController.nextPage(
                                duration: Duration(milliseconds: 300),
                                curve: Curves.easeInOut,
                              );
                            }
                          },
                          gradientColors: _onboardingData[_currentPage]['gradient'],
                          icon: _currentPage == _onboardingData.length - 1 
                              ? Icons.rocket_launch 
                              : Icons.arrow_forward,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOnboardingPage(Map<String, dynamic> data) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Icon
          Container(
            width: 120,
            height: 120,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: data['gradient'],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(60),
              boxShadow: [
                BoxShadow(
                  color: data['color'].withOpacity(0.3),
                  blurRadius: 20,
                  offset: Offset(0, 10),
                ),
              ],
            ),
            child: Center(
              child: Text(
                data['icon'],
                style: TextStyle(fontSize: 60),
              ),
            ),
          ),
          SizedBox(height: 48),
          
          // Title
          Text(
            data['title'],
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: Colors.grey[800],
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 16),
          
          // Subtitle
          Text(
            data['subtitle'],
            style: TextStyle(
              fontSize: 18,
              color: data['color'],
              fontWeight: FontWeight.w600,
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 24),
          
          // Description
          Text(
            data['description'],
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey[600],
              height: 1.5,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }
}
