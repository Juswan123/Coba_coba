// lib/screens/home_screen.dart
import 'package:flutter/material.dart';
import 'upload_screen.dart';

class HomeScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Makanan Info'),
        actions: [
          IconButton(
            icon: Icon(Icons.add),
            onPressed: () {
              // Navigasi ke Upload Screen
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => UploadScreen()),
              );
            },
          ),
        ],
      ),
      body: Center(
        child: Text('Daftar Makanan Akan Muncul Di Sini'),
      ),
      // Floating Action Button untuk upload
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          // Navigasi ke Upload Screen
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => UploadScreen()),
          );
        },
        child: Icon(Icons.add),
        backgroundColor: Colors.orange,
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
    );
  }
}