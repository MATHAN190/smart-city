// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:firebase_core/firebase_core.dart';
// import 'package:flutter/material.dart';
// import 'package:geocoding/geocoding.dart';
// import 'package:intl/intl.dart';

// class ViewVerifyPage extends StatefulWidget {
//   const ViewVerifyPage({super.key});

//   @override
//   State<ViewVerifyPage> createState() => _ViewVerifyPageState();
// }

// class _ViewVerifyPageState extends State<ViewVerifyPage> {
//   //address
//   Future<String> getFullAddress(double lat, double lng) async {
//     try {
//       List<Placemark> placemarks = await placemarkFromCoordinates(lat, lng);

//       Placemark place = placemarks.first;

//       String address = '';

//       if (place.street != null && place.street!.isNotEmpty) {
//         address += place.street!;
//       }

//       if (place.subLocality != null && place.subLocality!.isNotEmpty) {
//         address += ', ${place.subLocality}';
//       }

//       if (place.locality != null && place.locality!.isNotEmpty) {
//         address += ', ${place.locality}';
//       }

//       if (place.administrativeArea != null &&
//           place.administrativeArea!.isNotEmpty) {
//         address += ', ${place.administrativeArea}';
//       }

//       if (place.postalCode != null && place.postalCode!.isNotEmpty) {
//         address += ' - ${place.postalCode}';
//       }

//       return address;
//     } catch (e) {
//       print('Geocoding error: $e');
//       return 'Address not available';
//     }
//   }

//   String formatTimestamp(Timestamp timestamp) {
//     DateTime dateTime = timestamp.toDate();
//     return DateFormat('dd MMM yyyy, hh:mm a').format(dateTime);
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: Colors.white,
//       body: Column(
//         children: [
//           SizedBox(height: 55),
//           Text(
//             'Reports',
//             style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
//           ),
//           Expanded(
//             child: Padding(
//               padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
//               child: StreamBuilder<QuerySnapshot>(
//                 stream: FirebaseFirestore.instance
//                     .collection('reports')
//                     .orderBy('createdAt', descending: true)
//                     .snapshots(),
//                 builder: (context, snapshots) {
//                   if (!snapshots.hasData) {
//                     return Center(child: CircularProgressIndicator());
//                   }

//                   final reports = snapshots.data!.docs;
//                   return ListView.builder(
//                     itemCount: reports.length,
//                     itemBuilder: (context, index) {
//                       final report = reports[index];
//                       return Container(
//                         margin: const EdgeInsets.symmetric(
//                           horizontal: 6,
//                           vertical: 12,
//                         ),
//                         padding: const EdgeInsets.symmetric(
//                           horizontal: 12,
//                           vertical: 6,
//                         ),
//                         decoration: BoxDecoration(
//                           borderRadius: BorderRadius.circular(12),
//                           color: Colors.grey.shade100,
//                         ),
//                         child: Column(
//                           crossAxisAlignment: CrossAxisAlignment.start,
//                           children: [
//                             //Image
//                             if (report['imageUrl'] != null)
//                               ClipRRect(
//                                 borderRadius: BorderRadiusGeometry.circular(12),
//                                 child: Image.network(
//                                   report['imageUrl'],
//                                   fit: BoxFit.cover,
//                                   height: 160,
//                                   width: double.infinity,
//                                 ),
//                               ),
//                             SizedBox(height: 7),

//                             //Name
//                             Text(
//                               'Name : ${report['name']}',
//                               style: TextStyle(fontSize: 15),
//                             ),

//                             SizedBox(height: 7),
//                             Text(
//                               'Phone : ${report['phone']}',
//                               style: TextStyle(fontSize: 15),
//                             ),
//                             SizedBox(height: 7),
//                             //Problems
//                             Text(
//                               'Description: ${report['description']}',
//                               style: TextStyle(fontSize: 15),
//                             ),
//                             SizedBox(height: 7),
//                             //address using future
//                             FutureBuilder<String>(
//                               future: getFullAddress(
//                                 report['latitude'],
//                                 report['longitude'],
//                               ),
//                               builder: (context, snap) {
//                                 if (snap.connectionState ==
//                                     ConnectionState.waiting) {
//                                   return Text('Fetching address...');
//                                 }
//                                 return Text(
//                                   ' ${snap.data}',
//                                   style: TextStyle(fontSize: 15),
//                                 );
//                               },
//                             ),

//                             SizedBox(height: 7),

//                             Text(
//                               "Time: ${formatTimestamp(report['createdAt'])}",
//                               style: TextStyle(fontWeight: FontWeight.bold),
//                             ),

//                             SizedBox(height: 7),

//                             Text(
//                               "Status: ${report['status']}",
//                               style: TextStyle(
//                                 fontWeight: FontWeight.bold,
//                                 color: report['status'] == 'pending'
//                                     ? Colors.orange
//                                     : Colors.green,
//                               ),
//                             ),

//                             SizedBox(height: 10),

//                             //verify button
//                             if (report['status'] == 'pending')
//                               SizedBox(
//                                 width: double.infinity,
//                                 child: GestureDetector(
//                                   onTap: () async {
//                                     await FirebaseFirestore.instance
//                                         .collection('reports')
//                                         .doc(report.id)
//                                         .update({'status': 'verified'});

//                                     ScaffoldMessenger.of(context).showSnackBar(
//                                       SnackBar(
//                                         content: Text("Report Verified ✅"),
//                                       ),
//                                     );
//                                   },
//                                   child: Container(
//                                     decoration: BoxDecoration(
//                                       color: Colors.green,
//                                       borderRadius: BorderRadius.circular(12),
//                                     ),
//                                     padding: const EdgeInsets.symmetric(
//                                       horizontal: 12,
//                                       vertical: 6,
//                                     ),
//                                     child: Center(
//                                       child: Text(
//                                         'VERIFY',
//                                         style: TextStyle(
//                                           color: Colors.white,
//                                           fontWeight: FontWeight.bold,
//                                         ),
//                                       ),
//                                     ),
//                                   ),
//                                 ),
//                               ),
//                           ],
//                         ),
//                       );
//                     },
//                   );
//                 },
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }
