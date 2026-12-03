import 'package:depi_final_project/features/translation/presentation/cubit/favorites_cubit.dart';
import 'package:depi_final_project/features/translation/presentation/state/favorites_state.dart';
import 'package:depi_final_project/presentation/utils/app_colors.dart';
import 'package:depi_final_project/presentation/utils/app_styles.dart';
import 'package:depi_final_project/presentation/widgets/drawer_widgets/count_badge.dart';
import 'package:depi_final_project/presentation/widgets/drawer_widgets/custom_drawer_header_widget.dart';
import 'package:depi_final_project/presentation/widgets/drawer_widgets/drawer_item_widget.dart';
import 'package:depi_final_project/presentation/widgets/drawer_widgets/profile_list_tile_widget.dart';
import 'package:depi_final_project/services/auth_service.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class WordlyDrawer extends StatefulWidget {
  final int selectedIndex;
  final ValueChanged<int> onSelect;

  const WordlyDrawer({
    super.key,
    required this.selectedIndex,
    required this.onSelect,
  });

  @override
  State<WordlyDrawer> createState() => _WordlyDrawerState();
}

class _WordlyDrawerState extends State<WordlyDrawer> {
  @override
  Widget build(BuildContext context) {
    return Drawer(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.horizontal(right: Radius.circular(25)),
      ),
      child: SafeArea(
        child: Column(
          children: [
            CustomDrawerHeader(),
            StreamBuilder<User?>(
              stream: AuthService.instance.userChanges,
              initialData: AuthService.instance.currentUser,
              builder: (context, snapshot) => ProfileListTile(
                name: AuthService.nameOf(snapshot.data),
                // Shows the email under the name (replaces the mock job title).
                jobTitle: snapshot.data?.email ?? '',
              ),
            ),
            Divider(color: AppColors.paleLavender),
            DrawerItem(
              icon: Icons.translate,
              title: 'Translate',
              selected: widget.selectedIndex == 0,
              onTap: () => _select(0),
            ),
            DrawerItem(
              icon: Icons.star_border,
              title: 'Favourites',
              trailing: BlocSelector<FavoritesCubit, FavoritesState, int>(
                selector: (state) => state.items.length,
                builder: (context, count) => CountBadge(number: count),
              ),
              selected: widget.selectedIndex == 1,
              onTap: () => _select(1),
            ),
            DrawerItem(
              icon: Icons.settings,
              title: 'Settings',
              selected: widget.selectedIndex == 2,
              onTap: () => _select(2),
            ),
            Spacer(),
            Divider(color: AppColors.paleLavender),
            DrawerItem(
              icon: Icons.logout,
              color: AppColors.red,
              title: 'Log Out',
              textStyle: AppStyles.blackInterMediumRed15,
              onTap: _logOut,
            ),
          ],
        ),
      ),
    );
  }

  void _logOut() {
    Navigator.pop(context); // close drawer
    // main.dart listens to the session and shows the login screen.
    AuthService.instance.signOut();
  }

  void _select(int index) {
    Navigator.pop(context); // close drawer
    widget.onSelect(index);
  }
}
