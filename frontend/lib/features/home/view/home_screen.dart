import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:frontend/common/view/custom_package_advertisement.dart';
import 'package:frontend/common/view/dta_app_bar.dart';
import 'package:frontend/common/view/dta_horizontal_list.dart';
import 'package:frontend/constants/assets.dart';
import 'package:frontend/features/home/model/dta_horizontal_list_data.dart';
import 'package:frontend/features/home/view/setup_profile_section.dart';
import 'package:frontend/features/home/view/task_quick_details_card.dart';
import 'package:frontend/features/home/view/upcoming_task_card.dart';
import 'package:frontend/features/main/view/main_screen.dart';
import 'package:frontend/utils/extensions.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          children: [
            Stack(
              children: [
                const SetupProfileSection(),
                DTAAppBar(title: context.l10n.welcome),
              ],
            ),
            const SizedBox(height: 12),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 20),
              child: UpcomingTaskCard(),
            ),
            const SizedBox(height: 24),
            SizedBox(
              height: 145,
              child: ListView.builder(
                itemCount: 3,
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.only(left: 20, right: 4),
                itemBuilder: (_, index) {
                  return TaskQuickDetailsCard(
                    key: Key(index.toString()),
                    dateTime: DateTime.now(),
                    iconAsset: switch (index) {
                      0 => Assets.iconCalendar,
                      1 => Assets.iconMoney,
                      _ => Assets.iconBiBell,
                    },
                    title: switch (index) {
                      0 => context.l10n.wedding,
                      1 => context.l10n.budget,
                      _ => context.l10n.taskLabel(index),
                    },
                    value: switch (index) {
                      0 => '163',
                      1 => '41',
                      _ => '80',
                    },
                    valueUnit: switch (index) {
                      0 => context.l10n.days,
                      1 => context.l10n.spentPercent,
                      _ => context.l10n.donePercent,
                    },
                    onTap: () {},
                  );
                },
              ),
            ),
            DTAHorizontalList(
              title: context.l10n.tasks,
              items: [
                DTAHorizontalListData(
                  imageUrl: fakeTaskImage,
                  itemTitle: context.l10n.foodMenu,
                  isCompleted: false,
                  onTap: () {},
                ),
                DTAHorizontalListData(
                  imageUrl: fakeTaskImage,
                  itemTitle: context.l10n.guestList,
                  isCompleted: true,
                  onTap: () {},
                ),
                DTAHorizontalListData(
                  imageUrl: fakeTaskImage,
                  itemTitle: context.l10n.vendor,
                  isCompleted: false,
                  onTap: () {},
                ),
              ],
            ),
            DTAHorizontalList(
              title: context.l10n.vendors,
              itemSize: DTAHorizontalListItemSize.small,
              items: [
                DTAHorizontalListData(
                  imageUrl: fakeTaskImage,
                  itemTitle: context.l10n.decor,
                  onTap: () {},
                ),
                DTAHorizontalListData(
                  imageUrl: fakeTaskImage,
                  itemTitle: context.l10n.makeup,
                  onTap: () {},
                ),
                DTAHorizontalListData(
                  imageUrl: fakeTaskImage,
                  itemTitle: context.l10n.caterer,
                  onTap: () {},
                ),
                DTAHorizontalListData(
                  imageUrl: fakeTaskImage,
                  itemTitle: context.l10n.clothing,
                  onTap: () {},
                ),
              ],
            ),
            const CustomPackageAdvertisement(),
            DTAHorizontalList(
              title: context.l10n.trendingToday,
              tags: const ['#goldlehnga'],
              itemSize: DTAHorizontalListItemSize.large,
              items: [
                DTAHorizontalListData(
                  imageUrl: fakeTaskImage,
                  onTap: () {},
                ),
                DTAHorizontalListData(
                  imageUrl: fakeTaskImage,
                  onTap: () {},
                ),
              ],
            ),
            SizedBox(height: MainScreen.bottomNavBarHeight(context)),
          ],
        ),
      ),
    );
  }
}

const fakeTaskImage =
    'https://media.istockphoto.com/id/1290444763/photo/assorted-of-indian-dish-with-curry-dish-naan-chicken.jpg?s=612x612&w=0&k=20&c=5q09leP6_QnvdUEfsB6KUXDTTBJtl88bEwrDfRVNA0U=';
