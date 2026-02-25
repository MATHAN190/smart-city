import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:smart_city/core/utils/colors/smart_colors.dart';
import 'package:intl/intl.dart';
import 'package:smart_city/core/widgets/drawer/app_drawer.dart';

class ViewreportPage extends StatelessWidget {
  const ViewreportPage({super.key});

  @override
  Widget build(BuildContext context) {
    final FirebaseAuth auth = FirebaseAuth.instance;

    String formatTimestamp(Timestamp timestamp) {
      DateTime dateTime = timestamp.toDate();
      return DateFormat('dd MMM yyyy, hh:mm a').format(dateTime);
    }

    return Scaffold(
      backgroundColor: SmartColors.background,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(height: 55),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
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
                  'View Complaints',
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),

          //body
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('reports')
                  .where('email', isEqualTo: auth.currentUser?.email)
                  .orderBy('createdAt', descending: true)
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return Center(child: Text('Error: ${snapshot.error}'));
                }
                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return const Center(child: Text('No reports found'));
                }
                final reports = snapshot.data!.docs;

                return ListView.builder(
                  itemCount: reports.length,
                  itemBuilder: (context, index) {
                    final report = reports[index];
                    return Card(
                      margin: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      child: ListTile(
                        leading: report['imageUrl'] != null
                            ? ClipRRect(
                                borderRadius: BorderRadius.circular(6),
                                child: Image.network(
                                  report['imageUrl'],
                                  width: 100,
                                  height: 100,
                                  fit: BoxFit.cover,
                                ),
                              )
                            : Icon(Icons.report),
                        title: Text(report['name'] ?? 'No Name'),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(report['description'] ?? 'No Description'),
                            SizedBox(height: 4),
                            Text(
                              'Date: ${formatTimestamp(report['createdAt'])}',
                              style: TextStyle(fontSize: 12),
                            ),
                            SizedBox(height: 2),

                            // Text(
                            //   'Status: ${report['status'] ?? 'pending'}',
                            //   style: TextStyle(
                            //     fontWeight: FontWeight.bold,
                            //     color: report['status'] == 'pending'
                            //         ? Colors.orange
                            //         : Colors.green,
                            //   ),
                            // ),
                            Text(
                              report['status'] == 'rejected'
                                  ? 'Rejected: ${report['rejectReason'] ?? ''}'
                                  : 'Status: ${report['status']}',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: report['status'] == 'pending'
                                    ? Colors.orange
                                    : report['status'] == 'rejected'
                                    ? Colors.red
                                    : Colors.green,
                              ),
                            ),
                          ],
                        ),
                        isThreeLine: true,
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
