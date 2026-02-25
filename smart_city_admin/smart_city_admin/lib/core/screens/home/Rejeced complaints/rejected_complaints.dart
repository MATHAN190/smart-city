import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:geocoding/geocoding.dart';
import 'package:intl/intl.dart';
import 'package:smart_city_admin/core/screens/home/pending_complaints/pending_details_page.dart';

class RejectedComplaints extends StatefulWidget {
  const RejectedComplaints({super.key});

  @override
  State<RejectedComplaints> createState() => _PendingComplaintsState();
}

class _PendingComplaintsState extends State<RejectedComplaints> {
  //address
  Future<String> getFullAddress(double lat, double lng) async {
    try {
      List<Placemark> placemarks = await placemarkFromCoordinates(lat, lng);

      Placemark place = placemarks.first;

      String address = '';

      if (place.street != null && place.street!.isNotEmpty) {
        address += place.street!;
      }

      if (place.subLocality != null && place.subLocality!.isNotEmpty) {
        address += ', ${place.subLocality}';
      }

      if (place.locality != null && place.locality!.isNotEmpty) {
        address += ', ${place.locality}';
      }

      if (place.administrativeArea != null &&
          place.administrativeArea!.isNotEmpty) {
        address += ', ${place.administrativeArea}';
      }

      if (place.postalCode != null && place.postalCode!.isNotEmpty) {
        address += ' - ${place.postalCode}';
      }

      return address;
    } catch (e) {
      print('Geocoding error: $e');
      return 'Address not available';
    }
  }

  String formatTimestamp(Timestamp timestamp) {
    DateTime dateTime = timestamp.toDate();
    return DateFormat('dd MMM yyyy, hh:mm a').format(dateTime);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade200,
      body: Column(
        children: [
          SizedBox(height: 55),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              children: [
                GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: Container(
                    padding: EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                    decoration: BoxDecoration(
                      color: Colors.deepPurpleAccent,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Icon(Icons.arrow_back_ios_new, color: Colors.white),
                  ),
                ),
                SizedBox(width: 20),
                Text(
                  'Rejected Complaints',
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),

          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              child: StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance
                    .collection('reports')
                    .where('status', isEqualTo: 'rejected')
                    .orderBy('createdAt', descending: true)
                    .snapshots(),
                builder: (context, snapshots) {
                  if (snapshots.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (snapshots.hasError) {
                    return Center(
                      child: Text('Query Error: ${snapshots.error}'),
                    );
                  }

                  if (!snapshots.hasData || snapshots.data!.docs.isEmpty) {
                    return const Center(child: Text("No pending complaints"));
                  }

                  final reports = snapshots.data!.docs;
                  return ListView.builder(
                    itemCount: reports.length,
                    itemBuilder: (context, index) {
                      final report = reports[index];
                      return GestureDetector(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  ComplaintDetailsPage(reportId: report.id),
                            ),
                          );
                        },
                        child: Container(
                          margin: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 12,
                          ),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12),
                            color: Colors.white,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.grey.shade300,
                                offset: const Offset(6, 6),
                                blurRadius: 15,
                                spreadRadius: 1,
                              ),

                              const BoxShadow(
                                color: Colors.white,
                                offset: Offset(-6, -6),
                                blurRadius: 15,
                                spreadRadius: 1,
                              ),
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              //Image
                              if (report['imageUrl'] != null)
                                ClipRRect(
                                  borderRadius: BorderRadiusGeometry.circular(
                                    12,
                                  ),
                                  child: Image.network(
                                    report['imageUrl'],
                                    fit: BoxFit.cover,
                                    height: 160,
                                    width: double.infinity,
                                  ),
                                ),
                              SizedBox(height: 10),

                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // 👤 USER INFO
                                  infoRow(Icons.person, 'Name', report['name']),
                                  infoRow(
                                    Icons.phone,
                                    'Phone',
                                    report['phone'],
                                  ),
                                  infoRow(
                                    Icons.email,
                                    'Email',
                                    (report.data() as Map<String, dynamic>)
                                            .containsKey('email')
                                        ? report['email']
                                        : 'Not provided',
                                  ),

                                  const Divider(height: 20),

                                  // 📝 DESCRIPTION
                                  Text(
                                    'Description',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    report['description'],
                                    style: TextStyle(fontSize: 15),
                                  ),

                                  const SizedBox(height: 10),

                                  // 📍 ADDRESS
                                  FutureBuilder<String>(
                                    future: getFullAddress(
                                      report['latitude'],
                                      report['longitude'],
                                    ),
                                    builder: (context, snap) {
                                      if (snap.connectionState ==
                                          ConnectionState.waiting) {
                                        return infoRow(
                                          Icons.location_on,
                                          'Address',
                                          'Fetching address...',
                                        );
                                      }
                                      return infoRow(
                                        Icons.location_on,
                                        'Address',
                                        snap.data ?? 'Not available',
                                      );
                                    },
                                  ),

                                  const Divider(height: 20),

                                  // ⏰ TIME
                                  infoRow(
                                    Icons.access_time,
                                    'Reported At',
                                    formatTimestamp(report['createdAt']),
                                  ),

                                  const SizedBox(height: 8),

                                  // ❌ STATUS
                                  Row(
                                    children: [
                                      Icon(
                                        Icons.cancel,
                                        color: Colors.redAccent,
                                        size: 18,
                                      ),
                                      const SizedBox(width: 6),
                                      Text(
                                        'Rejected',
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          color: Colors.redAccent,
                                          fontSize: 15,
                                        ),
                                      ),
                                    ],
                                  ),

                                  const SizedBox(height: 6),

                                  // 📝 REJECT REASON
                                  Container(
                                    width: double.infinity,
                                    padding: const EdgeInsets.all(10),
                                    decoration: BoxDecoration(
                                      color: Colors.orange.shade50,
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'Reject Reason',
                                          style: TextStyle(
                                            fontWeight: FontWeight.bold,
                                            color: Colors.orange,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          report['rejectReason'] ??
                                              'No reason provided',
                                          style: TextStyle(fontSize: 14),
                                        ),
                                      ],
                                    ),
                                  ),

                                  const SizedBox(height: 8),

                                  // 📅 REJECTED TIME
                                  infoRow(
                                    Icons.event,
                                    'Rejected At',
                                    formatTimestamp(report['rejectedAt']),
                                  ),
                                ],
                              ),

                              //verify button
                              // if (report['status'] == 'pending');
                            ],
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget infoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: Colors.grey),
          const SizedBox(width: 8),
          Expanded(
            child: RichText(
              text: TextSpan(
                text: '$label : ',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                  fontSize: 14,
                ),
                children: [
                  TextSpan(
                    text: value,
                    style: TextStyle(
                      fontWeight: FontWeight.normal,
                      color: Colors.black87,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
