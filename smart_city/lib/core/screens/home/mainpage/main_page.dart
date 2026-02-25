import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:smart_city/core/screens/home/addReport_page/addReport_page.dart';
import 'package:smart_city/core/screens/home/viewReport_page/viewReport_page.dart';
import 'package:smart_city/core/utils/colors/smart_colors.dart';
import 'package:smart_city/core/widgets/drawer/app_drawer.dart';

class MainPage extends StatelessWidget {
  const MainPage({super.key});

  @override
  Widget build(BuildContext context) {
    User? currentUser = FirebaseAuth.instance.currentUser;
    return SafeArea(
      child: Scaffold(
        backgroundColor: SmartColors.background,
        appBar: AppBar(backgroundColor: SmartColors.background),
        drawer: AdminDrawer(
          userName: currentUser?.displayName ?? ' No name',
          userEmail: currentUser?.email ?? 'No main',
        ),
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Text(
                    'Smart City',
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                  ),
                ),
                SizedBox(height: 50),
                Row(
                  children: [
                    Expanded(
                      child: GestureDetector(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const AddreportPage(),
                            ),
                          );
                        },
                        child: Container(
                          height: 65,
                          margin: EdgeInsets.symmetric(horizontal: 10),
                          padding: const EdgeInsets.symmetric(
                            vertical: 7,
                            horizontal: 14,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.deepPurpleAccent,
                            borderRadius: BorderRadius.circular(15),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                'Register Complaint',
                                maxLines: 2,
                                style: TextStyle(
                                  color: SmartColors.background,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    Expanded(
                      child: GestureDetector(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const ViewreportPage(),
                            ),
                          );
                        },
                        child: Container(
                          height: 65,
                          margin: EdgeInsets.symmetric(horizontal: 10),
                          padding: const EdgeInsets.symmetric(
                            vertical: 7,
                            horizontal: 14,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.deepPurpleAccent,
                            borderRadius: BorderRadius.circular(15),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                'View Complaint',
                                style: TextStyle(
                                  color: SmartColors.background,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),

            Image.asset('assets/img/smart_back.png'),
            SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}
