import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:smart_city_admin/core/screens/home/Rejeced%20complaints/rejected_complaints.dart';
import 'package:smart_city_admin/core/screens/home/pending_complaints/pending_complaints.dart';
import 'package:smart_city_admin/core/screens/home/verified_complaints/verified_complaints.dart';
import 'package:smart_city_admin/core/widgets/app_drawer.dart';

class MainPage extends StatelessWidget {
  const MainPage({super.key});

  @override
  Widget build(BuildContext context) {
    final FirebaseAuth auth = FirebaseAuth.instance;
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(backgroundColor: Colors.white),
      drawer: AdminDrawer(
        userName: auth.currentUser!.displayName ?? 'no name',
        userEmail: auth.currentUser!.email ?? 'No mail',
      ),
      body: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Column(
          children: [
            Center(
              child: Image.asset(
                'assets/img/report.png',
                width: 300,
                height: 300,
                fit: BoxFit.cover,
              ),
            ),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                Expanded(
                  child: customContainer('Pending Complaints', () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const PendingComplaints(),
                      ),
                    );
                  }, Colors.deepPurpleAccent),
                ),
                SizedBox(width: 5),
                Expanded(
                  child: customContainer('Verified Complaints', () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const VerifiedComplaints(),
                      ),
                    );
                  }, Colors.deepPurpleAccent),
                ),
              ],
            ),

            SizedBox(height: 15),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
              child: customContainer('Rejected Complaints', () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const RejectedComplaints(),
                  ),
                );
              }, Colors.redAccent),
            ),
          ],
        ),
      ),
    );
  }

  Widget customContainer(String text, Function ontap, Color clr) {
    return GestureDetector(
      onTap: () {
        ontap();
      },
      child: Container(
        height: 65,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
        decoration: BoxDecoration(
          color: clr,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Center(
          child: Text(
            text,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ),
      ),
    );
  }
}
