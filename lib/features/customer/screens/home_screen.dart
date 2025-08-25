import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../../../core/providers/store_provider.dart';
import '../../../core/providers/auth_provider.dart';
import '../../../core/models/store_model.dart';
import '../../../core/theme/app_theme.dart';
import '../widgets/store_card.dart';
import '../widgets/category_chip.dart';
import '../widgets/search_bar.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<StoreProvider>(context, listen: false).loadStores();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.neutralBackground,
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async {
            await Provider.of<StoreProvider>(context, listen: false).loadStores();
          },
          child: CustomScrollView(
            slivers: [
              // App Bar
              SliverAppBar(
                floating: true,
                backgroundColor: Colors.white,
                elevation: 0,
                title: Consumer<AuthProvider>(
                  builder: (context, authProvider, _) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Hello, ${authProvider.user?.name ?? 'User'}!',
                          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: AppTheme.textPrimary,
                          ),
                        ),
                        Text(
                          'What would you like to order?',
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: AppTheme.textSecondary,
                          ),
                        ),
                      ],
                    );
                  },
                ),
                actions: [
                  IconButton(
                    icon: const Icon(Icons.notifications_outlined),
                    onPressed: () {
                      // TODO: Implement notifications
                    },
                  ),
                ],
              ),

              // Search Bar
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: CustomSearchBar(
                    onChanged: (query) {
                      Provider.of<StoreProvider>(context, listen: false)
                          .setSearchQuery(query);
                    },
                  ),
                ),
              ),

              // Categories
              SliverToBoxAdapter(
                child: SizedBox(
                  height: 50,
                  child: Consumer<StoreProvider>(
                    builder: (context, storeProvider, _) {
                      return ListView(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        children: [
                          CategoryChip(
                            label: 'All',
                            isSelected: storeProvider.selectedCategory == null,
                            onTap: () => storeProvider.setSelectedCategory(null),
                          ),
                          ...StoreCategory.values.map((category) {
                            return CategoryChip(
                              label: _getCategoryDisplayName(category),
                              isSelected: storeProvider.selectedCategory == category,
                              onTap: () => storeProvider.setSelectedCategory(category),
                            );
                          }),
                        ],
                      );
                    },
                  ),
                ),
              ),

              const SliverToBoxAdapter(child: SizedBox(height: 16)),

              // Stores List
              Consumer<StoreProvider>(
                builder: (context, storeProvider, _) {
                  if (storeProvider.isLoading) {
                    return const SliverFillRemaining(
                      child: Center(child: CircularProgressIndicator()),
                    );
                  }

                  if (storeProvider.errorMessage != null) {
                    return SliverFillRemaining(
                      child: Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.error_outline,
                              size: 64,
                              color: AppTheme.error,
                            ),
                            const SizedBox(height: 16),
                            Text(
                              storeProvider.errorMessage!,
                              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                color: AppTheme.textSecondary,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 16),
                            ElevatedButton(
                              onPressed: () => storeProvider.loadStores(),
                              child: const Text('Retry'),
                            ),
                          ],
                        ),
                      ),
                    );
                  }

                  final stores = storeProvider.filteredStores;

                  if (stores.isEmpty) {
                    return SliverFillRemaining(
                      child: Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.store_outlined,
                              size: 64,
                              color: AppTheme.textSecondary,
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'No stores found',
                              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                color: AppTheme.textSecondary,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Try adjusting your search or filters',
                              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                color: AppTheme.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }

                  return SliverPadding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    sliver: SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (context, index) {
                          final store = stores[index];
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 16),
                            child: StoreCard(
                              store: store,
                              onTap: () => context.push('/store/${store.id}'),
                            ),
                          );
                        },
                        childCount: stores.length,
                      ),
                    ),
                  );
                },
              ),

              const SliverToBoxAdapter(child: SizedBox(height: 100)),
            ],
          ),
        ),
      ),
    );
  }

  String _getCategoryDisplayName(StoreCategory category) {
    switch (category) {
      case StoreCategory.restaurant:
        return 'Restaurants';
      case StoreCategory.cafe:
        return 'Cafes';
      case StoreCategory.grocery:
        return 'Grocery';
      case StoreCategory.pharmacy:
        return 'Pharmacy';
      case StoreCategory.electronics:
        return 'Electronics';
      case StoreCategory.clothing:
        return 'Clothing';
      case StoreCategory.other:
        return 'Other';
    }
  }
}
