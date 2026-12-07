import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nayax_shop/core/extensions/theme_context_extension.dart';
import 'package:nayax_shop/core/extensions/theme_data_extension.dart';
import 'package:nayax_shop/core/routes/app_routes.dart';
import 'package:nayax_shop/core/widgets/nayax_shop_logo.dart';
import 'package:nayax_shop/features/products/cubits/products_cubit.dart';
import 'package:nayax_shop/features/products/cubits/products_state.dart';
import 'package:nayax_shop/features/products/widgets/category_filter_sheet.dart';
import 'package:nayax_shop/features/products/widgets/products_drawer.dart';
import 'package:nayax_shop/features/products/widgets/products_grid.dart';
import 'package:nayax_shop/features/products/widgets/products_header.dart';
import 'package:nayax_shop/features/products/widgets/products_pagination_footer.dart';

class ProductsPage extends StatefulWidget {
  const ProductsPage({super.key});

  @override
  State<ProductsPage> createState() => _ProductsPageState();
}

class _ProductsPageState extends State<ProductsPage> {
  static const _paginationThreshold = 300.0;
  final _scrollController = ScrollController(keepScrollOffset: false);

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_requestMoreNearEnd);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _requestMoreNearEnd() {
    if (!_scrollController.hasClients) return;
    final position = _scrollController.position;
    if (position.hasContentDimensions &&
        position.extentAfter <= _paginationThreshold) {
      context.read<ProductsCubit>().loadMoreProducts();
    }
  }

  Future<void> _openCategories() async {
    final cubit = context.read<ProductsCubit>();
    final appliedCategory = cubit.state.selectedCategory;
    cubit.loadCategories();

    final category = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (context) => BlocProvider.value(
        value: cubit,
        child: CategoryFilterSheet(appliedCategory: appliedCategory),
      ),
    );

    if (mounted && category != null) cubit.applyCategory(category);
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<ProductsCubit>();

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            const NayaxShopLogo(size: 32),
            SizedBox(width: context.themeData.spacing.sm),
            const Flexible(
              child: Text('Nayax Shop', overflow: TextOverflow.ellipsis),
            ),
          ],
        ),
      ),
      drawer: ProductsDrawer(
        user: cubit.user,
        onLogout: () => Navigator.of(
          context,
        ).pushAndRemoveUntil(AppRoutes.login(), (_) => false),
      ),
      body: SafeArea(
        top: false,
        child: BlocListener<ProductsCubit, ProductsState>(
          listenWhen: (previous, current) => switch (current.status) {
            // Iniciou o carregamento ou mudou a categoria
            ProductsStatus.loading =>
              !previous.isLoading ||
                  previous.selectedCategory != current.selectedCategory,

            // Concluiu um carregamento e ainda tem produtos pra recuperar
            ProductsStatus.success =>
              current.hasMore &&
                  current.paginationStatus == PaginationStatus.idle &&
                  (previous.status != ProductsStatus.success ||
                      previous.nextSkip != current.nextSkip),
            _ => false,
          },
          listener: (context, state) {
            if (state.isLoading) {
              if (_scrollController.hasClients) _scrollController.jumpTo(0);
              return;
            }

            // Garante a paginação em telas maiores, onde os produtos
            // carregados podem não ser suficientes pra gerar rolagem
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted) _requestMoreNearEnd();
            });
          },
          child: NotificationListener<ScrollMetricsNotification>(
            onNotification: (notification) {
              if (notification.depth == 0) _requestMoreNearEnd();
              return false;
            },
            child: CustomScrollView(
              controller: _scrollController,
              slivers: [
                SliverToBoxAdapter(
                  child: ProductsHeader(onFilter: _openCategories),
                ),
                ProductsGrid(
                  onProductTap: (product) => Navigator.of(
                    context,
                  ).push(AppRoutes.productDetails(product: product)),
                ),
                const SliverToBoxAdapter(child: ProductsPaginationFooter()),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
