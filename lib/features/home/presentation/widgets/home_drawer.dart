import 'package:flutter/material.dart';
import 'dart:io';
import 'package:go_router/go_router.dart';
import '../../../../core/widgets/app_drawer.dart';
import '../../../../core/di/injection_container.dart' as di;
import '../../../auth/domain/repositories/auth_repository.dart';
import '../../../auth/domain/entities/user.dart';

class HomeDrawer extends StatelessWidget {
  const HomeDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    return AppDrawer(
      menuItems: [
        FutureBuilder<User?>(
          future: di.sl<AuthRepository>().getCurrentUser(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return DrawerHeader(
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primary,
                ),
                child: const Center(
                  child: CircularProgressIndicator(color: Colors.white),
                ),
              );
            } else if (snapshot.hasData && snapshot.data != null) {
              final user = snapshot.data!;
              return UserAccountsDrawerHeader(
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primary,
                ),
                currentAccountPicture: user.instituteProfileUrl != null
                    ? CircleAvatar(
                        backgroundImage:
                            user.instituteProfileUrl!.startsWith('http')
                            ? NetworkImage(user.instituteProfileUrl!)
                            : FileImage(File(user.instituteProfileUrl!))
                                  as ImageProvider,
                        backgroundColor: Colors.white,
                      )
                    : const CircleAvatar(child: Icon(Icons.school, size: 40)),
                accountName: Text(
                  user.instituteName ?? 'Institute Name',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
                accountEmail: Text(user.name),
              );
            } else {
              return DrawerHeader(
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primary,
                ),
                child: const Text(
                  'Coaching Sheba',
                  style: TextStyle(color: Colors.white, fontSize: 24),
                ),
              );
            }
          },
        ),
        ListTile(
          leading: const Icon(Icons.dashboard),
          title: const Text('Dashboard'),
          onTap: () => Navigator.pop(context),
        ),
        ListTile(
          leading: const Icon(Icons.bar_chart),
          title: const Text('Reports'),
          onTap: () => {context.pushNamed('home')},
        ),
        const Divider(),
        ListTile(
          leading: const Icon(Icons.logout),
          title: const Text('Logout'),
          onTap: () {
            // TODO: call logout bloc
          },
        ),
      ],
    );
  }
}
