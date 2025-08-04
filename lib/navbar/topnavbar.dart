import 'package:flutter/material.dart';

class TopNavbar extends StatefulWidget implements PreferredSizeWidget {
  final String title;
  final bool showMenu;
  final VoidCallback? onNotificationPressed;
  final VoidCallback? onProfilePressed;
  final VoidCallback? onMenuPressed;
  final Color? backgroundColor;
  final Color? textColor;
  final int notificationCount;
  final ValueChanged<String>? onSearchChanged; // Callback baru untuk perubahan teks pencarian

  const TopNavbar({
    super.key,
    this.title = "My App",
    this.showMenu = true,
    this.onNotificationPressed,
    this.onProfilePressed,
    this.onMenuPressed,
    this.backgroundColor,
    this.textColor,
    this.notificationCount = 0,
    this.onSearchChanged, // Inisialisasi callback baru
  });

  @override
  _TopNavbarState createState() => _TopNavbarState();

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}

class _TopNavbarState extends State<TopNavbar> {
  bool _isSearching = false; // State untuk mengontrol tampilan search bar
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppBar(
      title: _isSearching
          ? TextField(
              controller: _searchController,
              autofocus: true,
              decoration: InputDecoration(
                hintText: 'Cari nama kepala keluarga...',
                hintStyle: TextStyle(color: widget.textColor ?? Colors.white70),
                border: InputBorder.none,
              ),
              style: TextStyle(color: widget.textColor ?? Colors.white, fontSize: 18),
              onChanged: widget.onSearchChanged, // Meneruskan perubahan teks ke callback
            )
          : Text(
              widget.title,
              style: TextStyle(
                color: widget.textColor ?? Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
      backgroundColor: widget.backgroundColor ?? Theme.of(context).primaryColor,
      elevation: 4,
      shadowColor: Colors.black26,
      leading: _isSearching // Jika sedang mencari, tampilkan tombol kembali/silang
          ? IconButton(
              icon: Icon(Icons.arrow_back, color: widget.textColor ?? Colors.white),
              onPressed: () {
                setState(() {
                  _isSearching = false;
                  _searchController.clear();
                });
                widget.onSearchChanged?.call(''); // Clear hasil pencarian
              },
            )
          : (widget.showMenu
              ? IconButton(
                  icon: Icon(Icons.menu, color: widget.textColor ?? Colors.white),
                  onPressed: widget.onMenuPressed ?? () => Scaffold.of(context).openDrawer(),
                )
              : null),
      actions: [
       
      
      ],
    );
  }
}