import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import '../services/firebase_service.dart';
import '../widgets/image_picker_widget.dart';
import 'package:makanan_info/models/food_item.dart';

class UploadScreen extends StatefulWidget {
  @override
  _UploadScreenState createState() => _UploadScreenState();
}

class _UploadScreenState extends State<UploadScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _restaurantController = TextEditingController();
  final TextEditingController _menuController = TextEditingController();
  final TextEditingController _priceController = TextEditingController();
  final TextEditingController _locationController = TextEditingController();
  final TextEditingController _mapsLinkController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _tagsController = TextEditingController();

  List<File> _selectedImages = [];
  LatLng? _selectedLocation;
  bool _isLoading = false;
  List<String> _tags = [];

  @override
  void initState() {
    super.initState();
    _getCurrentLocation();
  }

  Future<void> _getCurrentLocation() async {
    try {
      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      List<Placemark> placemarks = await placemarkFromCoordinates(
        position.latitude,
        position.longitude,
      );

      if (placemarks.isNotEmpty) {
        Placemark place = placemarks[0];
        setState(() {
          _selectedLocation = LatLng(position.latitude, position.longitude);
          _locationController.text =
          "${place.street ?? ''}, ${place.subLocality ?? ''}, ${place.locality ?? ''}";
          _mapsLinkController.text =
          "https://maps.google.com/?q=${position.latitude},${position.longitude}";
        });
      }
    } catch (e) {
      print("Error getting location: $e");
    }
  }

  Future<void> _pickImages() async {
    final List<XFile>? images = await ImagePicker().pickMultiImage(
      maxWidth: 1080,
      maxHeight: 1080,
      imageQuality: 85,
    );

    if (images != null) {
      setState(() {
        _selectedImages.addAll(images.map((xfile) => File(xfile.path)));
      });
    }
  }

  void _addTag() {
    if (_tagsController.text.isNotEmpty) {
      setState(() {
        _tags.add(_tagsController.text);
        _tagsController.clear();
      });
    }
  }

  void _removeTag(int index) {
    setState(() {
      _tags.removeAt(index);
    });
  }

  Future<void> _submitForm() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedImages.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Pilih minimal 1 foto')),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      // Upload images to Firebase Storage
      List<String> imageUrls = await FirebaseService.uploadImages(
        _selectedImages,
        'food_images',
      );

      // Create food item
      FoodItem foodItem = FoodItem(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        restaurantName: _restaurantController.text,
        menuName: _menuController.text,
        price: double.parse(_priceController.text),
        location: _locationController.text,
        googleMapsLink: _mapsLinkController.text,
        description: _descriptionController.text,
        imageUrls: imageUrls,
        tags: _tags,
        createdAt: DateTime.now(),
        userId: FirebaseService.currentUserId,
        userName: FirebaseService.currentUserName,
        userAvatar: FirebaseService.currentUserAvatar,
      );

      // Save to Firebase
      await FirebaseService.addFoodItem(foodItem);

      // Reset form
      _formKey.currentState!.reset();
      setState(() {
        _selectedImages.clear();
        _tags.clear();
        _selectedLocation = null;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Makanan berhasil diupload!')),
      );

      Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Upload Makanan'),
        actions: [
          IconButton(
            icon: Icon(Icons.check),
            onPressed: _isLoading ? null : _submitForm,
          ),
        ],
      ),
      body: _isLoading
          ? Center(child: CircularProgressIndicator())
          : Form(
        key: _formKey,
        child: ListView(
          padding: EdgeInsets.all(16),
          children: [
            // Image Picker
            ImagePickerWidget(
              selectedImages: _selectedImages,
              onPickImages: _pickImages,
              onRemoveImage: (index) {
                setState(() {
                  _selectedImages.removeAt(index);
                });
              },
            ),

            SizedBox(height: 20),

            // Restaurant Name
            TextFormField(
              controller: _restaurantController,
              decoration: InputDecoration(
                labelText: 'Nama Restoran',
                prefixIcon: Icon(Icons.restaurant),
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Nama restoran harus diisi';
                }
                return null;
              },
            ),

            SizedBox(height: 16),

            // Menu Name
            TextFormField(
              controller: _menuController,
              decoration: InputDecoration(
                labelText: 'Nama Menu',
                prefixIcon: Icon(Icons.fastfood),
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Nama menu harus diisi';
                }
                return null;
              },
            ),

            SizedBox(height: 16),

            // Price
            TextFormField(
              controller: _priceController,
              decoration: InputDecoration(
                labelText: 'Harga',
                prefixIcon: Icon(Icons.attach_money),
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.number,
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Harga harus diisi';
                }
                if (double.tryParse(value) == null) {
                  return 'Harga harus angka';
                }
                return null;
              },
            ),

            SizedBox(height: 16),

            // Location
            TextFormField(
              controller: _locationController,
              decoration: InputDecoration(
                labelText: 'Lokasi',
                prefixIcon: Icon(Icons.location_on),
                suffixIcon: IconButton(
                  icon: Icon(Icons.my_location),
                  onPressed: _getCurrentLocation,
                ),
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Lokasi harus diisi';
                }
                return null;
              },
            ),

            SizedBox(height: 16),

            // Google Maps Link
            TextFormField(
              controller: _mapsLinkController,
              decoration: InputDecoration(
                labelText: 'Link Google Maps (opsional)',
                prefixIcon: Icon(Icons.map),
                border: OutlineInputBorder(),
              ),
            ),

            SizedBox(height: 16),

            // Description
            TextFormField(
              controller: _descriptionController,
              decoration: InputDecoration(
                labelText: 'Deskripsi',
                prefixIcon: Icon(Icons.description),
                border: OutlineInputBorder(),
              ),
              maxLines: 3,
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Deskripsi harus diisi';
                }
                return null;
              },
            ),

            SizedBox(height: 16),

            // Tags
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Tags:'),
                Wrap(
                  spacing: 8,
                  children: _tags.map((tag) => Chip(
                    label: Text(tag),
                    onDeleted: () => _removeTag(_tags.indexOf(tag)),
                  )).toList(),
                ),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _tagsController,
                        decoration: InputDecoration(
                          labelText: 'Tambahkan tag',
                        ),
                        onFieldSubmitted: (_) => _addTag(),
                      ),
                    ),
                    IconButton(
                      icon: Icon(Icons.add),
                      onPressed: _addTag,
                    ),
                  ],
                ),
              ],
            ),

            SizedBox(height: 30),

            // Submit Button
            ElevatedButton(
              onPressed: _isLoading ? null : _submitForm,
              style: ElevatedButton.styleFrom(
                minimumSize: Size(double.infinity, 50),
              ),
              child: _isLoading
                  ? CircularProgressIndicator(color: Colors.white)
                  : Text('Upload Makanan'),
            ),
          ],
        ),
      ),
    );
  }
}