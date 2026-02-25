import 'dart:io';
import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:http/http.dart' as http;
import 'package:crypto/crypto.dart';

class ReportService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  /// Submit report with signed Cloudinary upload
  Future<void> submitReport({
    required String name,
    required String phone,
    required String description,
    required File image,
    required double lat,
    required double lng,
  }) async {
    // Upload image to Cloudinary
    final imageUrl = await _uploadSignedToCloudinary(image);
    if (imageUrl != null) {
      // Save report to Firestore
      await _firestore.collection('reports').add({
        'name': name,
        'phone': phone,
        'email':_auth.currentUser!.email,
        'description': description,
        'imageUrl': imageUrl,
        'latitude': lat,
        'longitude': lng,
        'status': "pending",
        'createdAt': FieldValue.serverTimestamp(),
      });
    } else {
      throw Exception("Image upload failed");
    }
  }

  /// Signed upload to Cloudinary
  Future<String?> _uploadSignedToCloudinary(File imageFile) async {
    String cloudName = "de9rjxmxr";
    String apiKey = "472483152234654";
    String apiSecret = "NcVc7qqjJs8NNkVHL7aT9Q7VsL0"; // Very secret!

    String timestamp = (DateTime.now().millisecondsSinceEpoch ~/ 1000)
        .toString();

    // Cloudinary signature (timestamp + apiSecret)
    String stringToSign = "timestamp=$timestamp$apiSecret";
    String signature = sha1.convert(utf8.encode(stringToSign)).toString();

    Uri uri = Uri.parse(
      "https://api.cloudinary.com/v1_1/$cloudName/image/upload",
    );
    var request = http.MultipartRequest("POST", uri);

    request.fields['api_key'] = apiKey;
    request.fields['timestamp'] = timestamp;
    request.fields['signature'] = signature;

    request.files.add(
      await http.MultipartFile.fromPath('file', imageFile.path),
    );

    try {
      var response = await request.send();
      var resString = await response.stream.bytesToString();
      var jsonMap = jsonDecode(resString);

      if (response.statusCode == 200) {
        return jsonMap['secure_url'];
      } else {
        print("Cloudinary Error: ${jsonMap['error']['message']}");
        return null;
      }
    } catch (e) {
      print("Exception during Cloudinary upload: $e");
      return null;
    }
  }
}
