import '../../../core/utils/infinite_scroll.dart';
import '../../../core/widgets/load_more_footer.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_shadows.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/utils/order_status_helper.dart';
import '../../../data/models/order_model.dart';
import '../../auth/viewmodel/auth_view_model.dart';
import '../viewmodel/orders_view_model.dart';
import '../../../shared/app_scaffold.dart';

class AccountOrdersScreen extends StatefulWidget {
  const AccountOrdersScreen({super.key});

  @override
  State<AccountOrdersScreen> createState() => _AccountOrdersScreenState();
}

class _AccountOrdersScreenState extends State<AccountOrdersScreen> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    setupInfiniteScroll(
      controller: _scrollController,
      onLoadMore: () => context.read<OrdersViewModel>().loadMore(),
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<OrdersViewModel>().fetchOrders();
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthViewModel>();
    final orders = context.watch<OrdersViewModel>();
    if (!auth.isAuthenticated) {
      return AppScaffold(title: 'Akun', body: Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
        const Icon(Icons.person_outline, size: 48, color: AppColors.muted),
        const SizedBox(height: 12),
        Text('Masuk untuk lihat akunmu', style: AppTextStyles.h3),
        const SizedBox(height: 16),
        ElevatedButton(onPressed: () => context.push('/login'), child: const Text('Masuk')),
      ])));
    }

    final mine = orders.ordersForUser(auth.user!.id);
    return AppScaffold(
      title: 'Riwayat Pesanan',
      body: RefreshIndicator(
        onRefresh: () => orders.fetchOrders(),
        child: orders.isLoading && mine.isEmpty
            ? const Center(child: CircularProgressIndicator())
            : mine.isEmpty
                ? ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    children: const [
                      SizedBox(height: 120),
                      EmptyState(
                        icon: Icons.receipt_long,
                        title: 'Belum ada pesanan',
                        description: 'Yuk jelajahi katalog dan mulai belanja.',
                      ),
                    ],
                  )
                : ListView.builder(
                    controller: _scrollController,
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                    itemCount: mine.length + 1,
                    itemBuilder: (_, i) {
                      if (i == mine.length) {
                        return LoadMoreFooter(
                          isLoading: orders.isLoadingMore,
                          hasMore: orders.hasMore,
                          isEmpty: mine.isEmpty,
                        );
                      }
                      final o = mine[i];
                      final status = effectiveStatus(o);
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: GestureDetector(
                        onTap: () async {
                          await context.push('/akun/pesanan/${o.id}');
                          if (context.mounted) await orders.fetchOrders();
                        },
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: AppColors.border),
                            boxShadow: AppShadows.soft,
                          ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(child: Text(o.orderNumber, style: AppTextStyles.h3)),
                                    const SizedBox(width: 8),
                                    Flexible(child: Wrap(
                                      alignment: WrapAlignment.end,
                                      runSpacing: 4,
                                      children: [
                                        if (o.refundStatus == 'menunggu') ...[
                                          Container(
                                            margin: const EdgeInsets.only(right: 6),
                                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                            decoration: BoxDecoration(
                                              color: AppColors.mustard.withValues(alpha: 0.15),
                                              borderRadius: BorderRadius.circular(999),
                                            ),
                                            child: Text('Menunggu refund', style: GoogleFonts.poppins(fontSize: 10, fontWeight: FontWeight.w600, color: const Color(0xFF8A6A1A))),
                                          ),
                                        ] else if (o.refundStatus == 'selesai') ...[
                                          Container(
                                            margin: const EdgeInsets.only(right: 6),
                                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                            decoration: BoxDecoration(
                                              color: AppColors.moss.withValues(alpha: 0.15),
                                              borderRadius: BorderRadius.circular(999),
                                            ),
                                            child: Text('Refund selesai', style: GoogleFonts.poppins(fontSize: 10, fontWeight: FontWeight.w600, color: AppColors.moss)),
                                          ),
                                        ],
                                        _StatusBadge(status: status),
                                      ],
                                    )),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(10),
                                    child: o.primaryImage == null
                                        ? const SizedBox(width: 52, height: 52, child: Icon(Icons.image_outlined, color: AppColors.muted))
                                        : Image.network(
                                            o.primaryImage!,
                                            width: 52,
                                            height: 52,
                                            fit: BoxFit.cover,
                                            errorBuilder: (_, __, ___) => const SizedBox(width: 52, height: 52, child: Icon(Icons.broken_image_outlined, color: AppColors.muted)),
                                          ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                    Text(o.productName, style: AppTextStyles.body),
                                    Text(o.variantLabel, style: GoogleFonts.poppins(fontSize: 12, color: AppColors.muted)),
                                    Text('${o.totalQuantity} item', style: GoogleFonts.poppins(fontSize: 12, color: AppColors.muted)),
                                  ])),
                                ]),
                                const SizedBox(height: 4),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(child: Text('${formatDateShort(o.pickupDate)} · ${o.pickupSlot}', style: AppTextStyles.caption)),
                                    const SizedBox(width: 8),
                                    Flexible(child: Text(formatRupiah(o.total), style: AppTextStyles.price, textAlign: TextAlign.end)),
                                  ],
                                ),
                              ],
                            ),
                        ),
                        ),
                      );
                    },
                  ),
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final OrderStatus status;
  const _StatusBadge({required this.status});
  @override
  Widget build(BuildContext context) {
    final (bg, fg) = switch (status) {
      OrderStatus.menungguBayar => (AppColors.mustard.withValues(alpha: 0.15), const Color(0xFF8A6A1A)),
      OrderStatus.lunas => (AppColors.moss.withValues(alpha: 0.15), AppColors.moss),
      OrderStatus.selesai => (AppColors.primary.withValues(alpha: 0.15), AppColors.primary),
      OrderStatus.dibatalkan => (AppColors.muted.withValues(alpha: 0.15), AppColors.muted),
      OrderStatus.kedaluwarsa => (AppColors.destructive.withValues(alpha: 0.15), AppColors.destructive),
      OrderStatus.lewatBatas => (AppColors.destructive.withValues(alpha: 0.15), AppColors.destructive),
    };
    return Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2), decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(999)), child: Text(status.label, style: GoogleFonts.poppins(fontSize: 11, fontWeight: FontWeight.w600, color: fg)));
  }
}
