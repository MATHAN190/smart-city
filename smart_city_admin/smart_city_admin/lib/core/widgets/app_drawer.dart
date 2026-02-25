import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:smart_city_admin/core/screens/home/auth_screen/login_page.dart';
import 'package:smart_city_admin/core/screens/home/main%20page/main_page.dart';
import 'package:smart_city_admin/core/screens/home/pending_complaints/pending_complaints.dart';
import 'package:smart_city_admin/core/service/auth_service.dart';

class AdminDrawer extends StatefulWidget {
  final String userName;
  final String userEmail;

  const AdminDrawer({
    super.key,
    required this.userName,
    required this.userEmail,
  });

  @override
  State<AdminDrawer> createState() => _AdminDrawerState();
}

class _AdminDrawerState extends State<AdminDrawer> {
  String appVersion = "";

  @override
  void initState() {
    super.initState();
    _getAppVersion();
  }

  Future<void> _getAppVersion() async {
    PackageInfo packageInfo = await PackageInfo.fromPlatform();
    setState(() {
      appVersion = packageInfo.version;
    });
  }

  @override
  Widget build(BuildContext context) {
    final auth = AuthServices();
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          DrawerHeader(
            decoration: BoxDecoration(color: Colors.deepPurpleAccent),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CircleAvatar(radius: 30, child: Icon(Icons.person)),
                SizedBox(height: 10),

                Text(
                  widget.userEmail,
                  style: TextStyle(color: Colors.white70, fontSize: 14),
                ),
              ],
            ),
          ),
          ListTile(
            leading: Icon(Icons.add),
            title: Text('Submit Issue'),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const MainPage()),
              );
            },
          ),
          ListTile(
            leading: Icon(Icons.report),
            title: Text('Pending complaints'),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const PendingComplaints(),
                ),
              );
            },
          ),
          // ListTile(
          //   leading: Icon(Icons.view_list),
          //   title: Text('View Issues'),
          //   onTap: () {
          //     // Navigator.push(
          //     //   context,
          //     //   MaterialPageRoute(builder: (context) => const ViewreportPage()),
          //     // );
          //   },
          // ),
          ListTile(
            leading: Icon(Icons.rule),
            title: Text('Terms & conditions'),
            onTap: () {},
          ),
          Divider(),
          ListTile(
            leading: Icon(Icons.logout),
            title: Text('Logout'),
            onTap: () {
              // Logout logic
              auth.logout();
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (context) => const LoginPage()),
                (route) => false,
              );
            },
          ),

          SizedBox(height: 100),
          Center(
            child: Text(
              "App v$appVersion",
              style: TextStyle(color: Colors.grey, fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }
}
