import 'package:flutter/material.dart';

class BottomNavItem {
  final IconData icon;
  final IconData activeIcon;
  final String label;

  BottomNavItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
  });
}

class BottomNavbar extends StatelessWidget {
  final int currentIndex;
  final Function(int) onTap;
  final List<BottomNavItem> items;
  final Color? selectedItemColor;
  final Color? unselectedItemColor;

  const BottomNavbar({
    Key? key,
    required this.currentIndex,
    required this.onTap,
    required this.items,
    this.selectedItemColor,
    this.unselectedItemColor,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(20),
          topRight: Radius.circular(20),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 20,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(20),
          topRight: Radius.circular(20),
        ),
        child: BottomNavigationBar(
          currentIndex: currentIndex,
          onTap: onTap,
          type: BottomNavigationBarType.fixed,
          backgroundColor: Colors.white,
          selectedItemColor: selectedItemColor ?? const Color(0xFF4285F4),
          unselectedItemColor: unselectedItemColor ?? Colors.grey[500],
          selectedLabelStyle: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            height: 1.5,
          ),
          unselectedLabelStyle: const TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w400,
            height: 1.5,
          ),
          elevation: 0,
          items: items.asMap().entries.map((entry) {
            int index = entry.key;
            BottomNavItem item = entry.value;
            bool isSelected = index == currentIndex;
            
            return BottomNavigationBarItem(
              icon: _buildAnimatedIcon(
                isSelected ? item.activeIcon : item.icon,
                isSelected,
                selectedItemColor ?? const Color(0xFF4285F4),
                unselectedItemColor ?? Colors.grey[500]!,
              ),
              label: item.label,
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildAnimatedIcon(
    IconData iconData,
    bool isSelected,
    Color selectedColor,
    Color unselectedColor,
  ) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeInOut,
      padding: EdgeInsets.all(isSelected ? 8.0 : 6.0),
      decoration: BoxDecoration(
        color: isSelected ? selectedColor.withOpacity(0.15) : Colors.transparent,
        borderRadius: BorderRadius.circular(12),
      ),
      child: AnimatedScale(
        scale: isSelected ? 1.1 : 1.0,
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeInOut,
        child: Icon(
          iconData,
          size: isSelected ? 24 : 22,
          color: isSelected ? selectedColor : unselectedColor,
        ),
      ),
    );
  }
}

// Alternative modern bottom navbar dengan floating action button style
class ModernBottomNavbar extends StatelessWidget {
  final int currentIndex;
  final Function(int) onTap;
  final List<BottomNavItem> items;
  final Color? selectedItemColor;
  final Color? unselectedItemColor;

  const ModernBottomNavbar({
    Key? key,
    required this.currentIndex,
    required this.onTap,
    required this.items,
    this.selectedItemColor,
    this.unselectedItemColor,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 80,
      margin: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(25),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.15),
            blurRadius: 25,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: items.asMap().entries.map((entry) {
          int index = entry.key;
          BottomNavItem item = entry.value;
          bool isSelected = index == currentIndex;
          
          return Expanded(
            child: GestureDetector(
              onTap: () => onTap(index),
              child: Container(
                height: double.infinity,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.easeInOut,
                      padding: EdgeInsets.all(isSelected ? 10.0 : 8.0),
                      decoration: BoxDecoration(
                        color: isSelected 
                          ? (selectedItemColor ?? const Color(0xFF4285F4)).withOpacity(0.2)
                          : Colors.transparent,
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: Icon(
                        isSelected ? item.activeIcon : item.icon,
                        size: isSelected ? 26 : 22,
                        color: isSelected 
                          ? (selectedItemColor ?? const Color(0xFF4285F4))
                          : (unselectedItemColor ?? Colors.grey[500]),
                      ),
                    ),
                    const SizedBox(height: 4),
                    AnimatedDefaultTextStyle(
                      duration: const Duration(milliseconds: 200),
                      style: TextStyle(
                        fontSize: isSelected ? 11 : 10,
                        fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                        color: isSelected 
                          ? (selectedItemColor ?? const Color(0xFF4285F4))
                          : (unselectedItemColor ?? Colors.grey[500]),
                      ),
                      child: Text(
                        item.label,
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}