import 'dart:io';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:image_picker/image_picker.dart';
import 'package:smart_city/core/service/report_service.dart';
import 'package:smart_city/core/utils/colors/smart_colors.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';

class AddreportPage extends StatefulWidget {
  const AddreportPage({super.key});

  @override
  State<AddreportPage> createState() => _AddreportPageState();
}

class _AddreportPageState extends State<AddreportPage> {
  final _reportService = ReportService();
  bool isSubmitting = false;

  // Controllers
  final nameController = TextEditingController();
  final phoneNumberController = TextEditingController();
  final discripController = TextEditingController();

  // Location
  double? latitude;
  double? longitude;
  bool locationLoading = false;

  // Image
  File? selectedImage;
  bool imageLoaded = false;

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.camera);
    if (image != null) {
      // Compress the image
      final compressedImage = await compressFile(File(image.path));

      setState(() {
        selectedImage = compressedImage;
        imageLoaded = true;
      });
    }
  }

  Future<File> compressFile(File file) async {
    final filePath = file.absolute.path;

    //compressed file
    final lastIndex = filePath.lastIndexOf(RegExp(r'.jp'));
    final outPath = "${filePath.substring(0, lastIndex)}_compressed.jpg";

    var result = await FlutterImageCompress.compressAndGetFile(
      file.absolute.path,
      outPath,
      quality: 70,
      minWidth: 800,
      minHeight: 800,
    );

    return result != null ? File(result.path) : file;
  }

  // Get location
  Future<void> _getLocation() async {
    setState(() => locationLoading = true);

    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      await Geolocator.openLocationSettings();
      setState(() => locationLoading = false);
      return;
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.deniedForever) {
      setState(() => locationLoading = false);
      return;
    }

    Position position = await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
    );

    setState(() {
      latitude = position.latitude;
      longitude = position.longitude;
      locationLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: SmartColors.background,
      body: SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: 45),
            Row(
              children: [
                GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.deepPurpleAccent,
                      borderRadius: BorderRadius.circular(50),
                    ),
                    child: Icon(Icons.arrow_back_ios_new, color: Colors.white),
                  ),
                ),
                SizedBox(width: 20),
                Text(
                  'Add Report',
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            SizedBox(height: 20),

            // Name
            _buildTextField(nameController, 'Name', 'Enter your Name'),

            // Phone
            _buildTextField(
              phoneNumberController,
              'Phone No',
              'Enter your Phone No',
            ),

            // Description
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: TextField(
                  controller: discripController,
                  maxLines: 4,
                  decoration: InputDecoration(
                    hintText: "Describe the issue",
                    border: InputBorder.none,
                  ),
                ),
              ),
            ),

            SizedBox(height: 20),

            // Image & Location buttons
            Row(
              children: [
                // Image
                Expanded(
                  child: GestureDetector(
                    onTap: _pickImage,
                    child: Container(
                      margin: EdgeInsets.symmetric(horizontal: 10),
                      padding: EdgeInsets.symmetric(vertical: 12),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        color: imageLoaded
                            ? SmartColors.verified
                            : Colors.deepPurpleAccent,
                      ),
                      child: Column(
                        children: [
                          Icon(
                            imageLoaded ? Icons.done : Icons.add_a_photo,
                            color: Colors.white,
                          ),
                          SizedBox(height: 5),
                          Text(
                            imageLoaded ? 'Done' : 'Add Photo',
                            style: TextStyle(color: Colors.white),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                // Location
                Expanded(
                  child: GestureDetector(
                    onTap: _getLocation,
                    child: Container(
                      margin: EdgeInsets.symmetric(horizontal: 10),
                      padding: EdgeInsets.symmetric(vertical: 12),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        color: (latitude != null)
                            ? SmartColors.verified
                            : Colors.deepPurpleAccent,
                      ),
                      child: Column(
                        children: [
                          locationLoading
                              ? CircularProgressIndicator(color: Colors.white)
                              : Icon(Icons.gps_fixed, color: Colors.white),
                          SizedBox(height: 5),
                          Text(
                            'Current location',
                            style: TextStyle(color: Colors.white),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),

            SizedBox(height: 20),

            // **Preview Image below buttons**
            if (selectedImage != null)
              Container(
                margin: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                height: 200,
                width: double.infinity,
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey),
                  borderRadius: BorderRadius.circular(12),
                  image: DecorationImage(
                    image: FileImage(selectedImage!),
                    fit: BoxFit.cover,
                  ),
                ),
              ),

            // Submit button
            GestureDetector(
              onTap: _onSubmit,
              child: Container(
                width: double.infinity,
                height: 65,
                margin: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: isSubmitting ? Colors.grey : Colors.deepPurpleAccent,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Center(
                  child: isSubmitting
                      ? CircularProgressIndicator(color: Colors.white)
                      : Text(
                          "Submit",
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField(
    TextEditingController controller,
    String label,
    String hint,
  ) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: SizedBox(
        height: 45,
        child: TextField(
          controller: controller,
          decoration: InputDecoration(
            label: Text(label),
            hintText: hint,
            border: OutlineInputBorder(),
          ),
        ),
      ),
    );
  }

  Future<void> _onSubmit() async {
    if (nameController.text.isEmpty ||
        phoneNumberController.text.isEmpty ||
        discripController.text.isEmpty ||
        selectedImage == null ||
        latitude == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Please fill all fields & add image/location')),
      );
      return;
    }

    // Confirmation dialog
    bool confirm = await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Confirm Submission'),
        content: Text('Are you sure you want to submit this report?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text('OK'),
          ),
        ],
      ),
    );

    if (!confirm) return;

    setState(() => isSubmitting = true);

    try {
      await _reportService.submitReport(
        name: nameController.text,
        phone: phoneNumberController.text,
        description: discripController.text,
        image: selectedImage!,
        lat: latitude!,
        lng: longitude!,
      );

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Report submitted successfully!')));

      // **Clear fields & image immediately**
      setState(() {
        nameController.clear();
        phoneNumberController.clear();
        discripController.clear();
        selectedImage = null;
        imageLoaded = false;
        latitude = null;
        longitude = null;
      });
      Navigator.pop(context);
    } catch (e) {
      print(e);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error: $e')));
    } finally {
      setState(() => isSubmitting = false);
    }
  }

  @override
  void dispose() {
    nameController.dispose();
    phoneNumberController.dispose();
    discripController.dispose();
    super.dispose();
  }
}
